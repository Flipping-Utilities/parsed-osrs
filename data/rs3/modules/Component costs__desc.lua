local p = {}

local compcost = require('Module:Component costs')
local coins = require('Module:Currency')._amount
local plinkp = require('Module:Plink')._plinkp
local compdata = mw.loadData('Module:Component costs/data')
local lang = mw.language.getContentLanguage()

local expl = {
    ['min'] = 'Cost is calculated using the cheapest price/material, from the following list of items. Compare this to actual prices calculated by the [[Calculator:Disassembly by material/%s|Disassembly by material calculator]].',
    ['avg'] = 'Cost is calculated using the average price/material for the following list of items. Compare this to actual prices calculated by the [[Calculator:Disassembly by material/%s|Disassembly by material calculator]].',
    ['traded-avg'] = 'Cost is calculated using the weighted mean of the price/material for the following list of items. Compare it to actual prices calculated by the [[Calculator:Disassembly by material/%s|Disassembly by material calculator]].'
}
local introstr = "The calculated approximate price/material for %s is %s.<br>The following reason is given: ''%s'' "
local methoderr = "<span class=\"text-red\">Unrecognised method: %s</span>"
local item_level_str = ' <span style="font-size:smaller;">(item level 9+)</span>'

local function build_items_table(pdata)
    if not pdata.items then
        return nil
    end

    local tbl = mw.html.create('table')
    tbl:addClass('wikitable sortable autosort=3,a mw-collapsible mw-collapsed text-align-right align-left-2')
        :tag('caption'):wikitext("Items used")

    local tr = tbl:tag('tr')
        :tag('th'):attr('colspan', '2'):wikitext('Item'):done()
        :tag('th'):wikitext('Cost per item'):done()
        :tag('th'):wikitext('Cost per mat'):done()
        :tag('th'):wikitext('Buy limit'):done()
        :tag('th'):wikitext('Volume'):done()

    for name, v in pairs(pdata.items) do
        tr = tbl:tag('tr')

        tr:tag('td'):addClass('plinkt-image'):wikitext(plinkp(name)):done()
        local itemName = string.format('[[%s|%s]]', name, name)
        if v.augmented then
            itemName = itemName .. item_level_str
        end
        tr:tag('td'):addClass('plinkt-link'):wikitext(itemName):done()
        if v.itemPrice then
            tr:tag('td'):wikitext(coins(v.itemPrice, 'coins')):done()
        else
            tr:tag('td'):addClass('table-na'):wikitext('Unknown'):done()
        end
        if v.pricePerComp then
            tr:tag('td'):wikitext(coins(math.floor(v.pricePerComp + 0.5), 'coins')):done()
        else
            tr:tag('td'):addClass('table-na'):wikitext('Unknown'):done()
        end
        if v.buyLimit then
            tr:tag('td'):wikitext(lang:formatNum(v.buyLimit)):done()
        else
            tr:tag('td'):addClass('table-na'):wikitext('N/A'):done()
        end
        if v.volume then
            tr:tag('td'):wikitext(lang:formatNum(v.volume)):done()
        else
            tr:tag('td'):addClass('table-na'):wikitext('N/A'):done()
        end
    end

    return tbl
end

local function build_reason_ret(ret, pdata, cdata)
	if pdata.noteSimple then
		ret:wikitext("''"..pdata.noteSimple.."''")
	end
	if pdata.noteSimple and cdata.reason then
		ret:wikitext("<br>")
	end
    if cdata.reason then
        ret:wikitext(cdata.reason)
    end
end

local function build_expl_ret(ret, cdata, comp)
	if expl[cdata.method] then
        local subpg = string.gsub(string.gsub(comp, ' parts', ''), ' components', '')
        ret:wikitext(string.format(expl[cdata.method], subpg))
    else
        ret:wikitext(string.format(methoderr, comp))
    end
end

-- Used by [[RuneScape:Material prices]]
function p.row(frame)
    local args = frame.args
    local comp = args[1]
    if not comp or comp == '' then
        comp = frame:getParent().args[1]
    end
    if not comp or comp == '' then
        error('No material type provided')
    end

    local cdata = compdata[comp]
    local pdata = compcost._main(comp)

    local priceCell
    if pdata.price ~= nil then
        priceCell = coins(pdata.price, 'coins')
    else
        priceCell = 'Unknown'
    end

    local retReason = mw.html.create('')
    build_reason_ret(retReason, pdata, cdata)

    local retExpl = mw.html.create('')
    build_expl_ret(retExpl, cdata, comp)
    
    local retTbl = mw.html.create('')
    local tbl = build_items_table(pdata)
    if tbl then
        retTbl:node(tbl)
    end

    return priceCell .. '||' .. tostring(retReason) .. '||' .. tostring(retExpl) .. '<br>' .. tostring(retTbl)
end

function p.main(frame)
    local args = frame:getParent().args
    return p._main(args[1], args[2])
end

function p._main(comp, part)
    local cdata = compdata[comp]
    local pdata = compcost._main(comp)
    
    local ret = mw.html.create('')

    if part == 'reason' then
    	build_reason_ret(ret, pdata, cdata)
	    return ret
    end
    
    if part == 'explanation' then
    	build_expl_ret(retExpl, cdata, comp)
	    return ret
    end
	
	local tbl = build_items_table(pdata)
    if part == 'items' then
	    if tbl then
	        ret:node(tbl)
	    end
	    return ret
    end

    local pprice = pdata['price']
    ret:wikitext(string.format(introstr, comp, pprice ~= nil and coins(pdata.price, 'nocoinsc') or 'unknown', pdata.note))
    if expl[cdata.method] then
        local subpg = string.gsub(string.gsub(comp, ' parts', ''), ' components', '')
        ret:wikitext("<br>"..string.format(expl[cdata.method], subpg))
    else
        ret:wikitext("<br>"..string.format(methoderr, comp))
    end

    if cdata.reason then
        ret:wikitext("<br>"..cdata.reason)
    end

    if tbl then
    	ret:wikitext("<br>")
        ret:node(tbl)
    end

    return ret
end

return p