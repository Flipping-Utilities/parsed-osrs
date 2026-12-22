-- <pre>
local p = {}
 
local mdata = mw.loadData('Module:Perks/materials')
local namedata = mw.loadData('Module:Perks/data')
local checkmark = '[[File:Yes check.svg|18px|center|link=]]'

function p.main(frame)
    local arg = frame:getParent().args[1] or ''
    local _arg = mw.text.decode(arg)
    _arg = string.lower(_arg)
    _arg = _arg:gsub('components?',''):gsub('parts?','')
    _arg = mw.text.trim(_arg)

    local argdata = mdata[_arg]
    if not argdata then
        return 'No such material as ' .. arg
    end

    local perks_exist = argdata.perks ~= nil
    local ancient_perks_exist = argdata.ancientperks ~= nil

    local total_cols = 0
    if perks_exist then
        total_cols = total_cols + 5
    end
    if ancient_perks_exist then
        total_cols = total_cols + 9
    end

    local ret = mw.html.create('table')
            :addClass('wikitable perklist perklist-list')
            :tag('tr')
                :tag('th')
                    :attr('colspan','2')
                    :attr('rowspan','3')
                    :wikitext('Perk')
                :done()
                :tag('th')
                    :attr('colspan','3')
                    :attr('rowspan','2')
                    :wikitext('Gizmos')
                :done()
                :tag('th')
                    :attr('colspan',total_cols)
                    :attr('rowspan','1')
                    :wikitext('Perk ranks available with X materials')
                :done()
            :done()

    local row = ret:tag('tr')
    if perks_exist then
            row:tag('th')
                    :attr('colspan','5')
                    :wikitext("Standard gizmo")
                :done()
    end
    if ancient_perks_exist then
            row:tag('th')
                    :attr('colspan','9')
                    :addClass('perklist-ancient')
                    :wikitext("Ancient gizmo")
                :done()
    end
        row = ret:tag('tr')
            row:tag('th')
                    :css('width','50px')
                    :wikitext('Weapon')
                :done()
                :tag('th')
                    :css('width','50px')
                    :wikitext('Armour')
                :done()
                :tag('th')
                    :css('width','50px')
                    :wikitext('Tool')
                :done()

    if perks_exist then
            row:tag('th')
                    :css('width','35px')
                    :wikitext('1')
                :done()
                :tag('th')
                    :css('width','35px')
                    :wikitext('2')
                :done()
                :tag('th')
                    :css('width','35px')
                    :wikitext('3')
                :done()
                :tag('th')
                    :css('width','35px')
                    :wikitext('4')
                :done()
                :tag('th')
                    :css('width','35px')
                    :wikitext('5')
                :done()
    end

    if ancient_perks_exist then
            row:tag('th')
                    :css('width','35px')
                    :addClass('perklist-ancient')
                    :wikitext('1')
                :done()
                :tag('th')
                    :css('width','35px')
                    :addClass('perklist-ancient')
                    :wikitext('2')
                :done()
                :tag('th')
                    :css('width','35px')
                    :addClass('perklist-ancient')
                    :wikitext('3')
                :done()
                :tag('th')
                    :css('width','35px')
                    :addClass('perklist-ancient')
                    :wikitext('4')
                :done()
                :tag('th')
                    :css('width','35px')
                    :addClass('perklist-ancient')
                    :wikitext('5')
                :done()
                :tag('th')
                    :css('width','35px')
                    :addClass('perklist-ancient')
                    :wikitext('6')
                :done()
                :tag('th')
                    :css('width','35px')
                    :addClass('perklist-ancient')
                    :wikitext('7')
                :done()
                :tag('th')
                    :css('width','35px')
                    :addClass('perklist-ancient')
                    :wikitext('8')
                :done()
                :tag('th')
                    :css('width','35px')
                    :addClass('perklist-ancient')
                    :wikitext('9')
                :done()
    end
    row:done()

    local perk_names = {}
    if perks_exist then
        for name, _ in pairs(argdata.perks) do
            perk_names[name] = true
        end
    end
    if ancient_perks_exist then
        for name, _ in pairs(argdata.ancientperks) do
            perk_names[name] = true
        end
    end

    for x, _ in pairs(perk_names) do
        local newrow = ret:tag('tr')
        local _perk = namedata[x]
        local perkname = _perk.name
        local perknameclean = string.gsub(perkname,' %(perk%)','')
        newrow
            :tag('td')
                :css({ padding = '4px' })
                :addClass('perk-background')
                :wikitext(string.format('[[File:%s.png|link=%s|center]]',perkname,perkname))
            :done()
            :tag('td')
                :wikitext(string.format('[[%s|%s]]',perkname,perknameclean))
            :done()
            :tag('td')
                :wikitext(_perk.weapon and checkmark or '')
            :done()
            :tag('td')
                :wikitext(_perk.armour and checkmark or '')
            :done()
            :tag('td')
                :wikitext(_perk.tool and checkmark or '')
            :done()

        if perks_exist then
            local perks = argdata.perks[x]
            if perks then
                for _, w in ipairs(perks) do
                    local a,b = w[1],w[2]
                    local c
                    if a == b then
                        c = a
                    else
                        c = mw.ustring.format('%s–%s',a,b)
                    end
                    local newtd = newrow:tag('td')
                    if c == 0 then
                        newtd:addClass('table-na')
                    end
                    newtd:css({ ['text-align'] = 'right' })
                            :wikitext(c)
                        :done()
                end
            else
                for _ = 1, 5 do
                    newrow:tag('td')
                        :addClass('table-na')
                        :css({ ['text-align'] = 'right' })
                        :wikitext(0)
                    :done()
                end
            end
        end

        if ancient_perks_exist then
            local perks = argdata.ancientperks[x]
            if perks then
                for _, w in ipairs(perks) do
                    local a,b = w[1],w[2]
                    local c
                    if a == b then
                        c = a
                    else
                        c = mw.ustring.format('%s–%s',a,b)
                    end
                    local newtd = newrow:tag('td')
                    newtd:addClass('perklist-ancient')
                    if c == 0 then
                        newtd:addClass('table-na')
                    end
                    newtd:css({ ['text-align'] = 'right' })
                            :wikitext(c)
                        :done()
                end
            else
                for _ = 1, 9 do
                    newrow:tag('td')
                        :addClass('table-na')
                        :css({ ['text-align'] = 'right' })
                        :wikitext(0)
                    :done()
                end
            end
        end
        newrow:done()
    end

    return ret
end

return p