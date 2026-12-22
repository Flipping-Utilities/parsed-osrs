local p = {}


local globalData = {
    ['1 February 2018'] = {
        ['the magister'] = {
            15388, 6712, 6012, 5482, 5026, 5000, 4909, 4658, 4491, 4423
        }
    },
    ['13 December 2018'] = {
        ['the magister'] = {
            22169, 11393, 11163, 11111, 10735, 10000, 9262, 9134, 9068, 8880, 7634, 6700, 6577, 5751, 5542, 5422, 5382, 5378, 5353, 5284,
            im = { 1639, 1631, 1495, 1460, 1416, 1368, 1339, 1328, 1316, 1300, 1300, 1300, 1296, 1280, 1249, 1220, 1217, 1199, 1194, 1193},
            hcim = { 112, 100, 96, 91, 3, 1, 1 }
        }

    },
    ['1 May 2019'] = {
        ['the magister'] = {
	        25015, 22169, 13081, 12245, 11976, 11393, 11111, 10510, 10308, 9636,
	        im = { 1995, 1647, 1631, 1608, 1594, 1543, 1524, 1477, 1460, 1418, },
	        hcim = { 112, 100, 96, 91, 37, 1, 1, 1 }
        }
    }
}

local nicename = {
    ['the magister'] = 'The Magister'
}


local dataLookup = {
    '1 February 2018',
    '13 December 2018',
    '1 May 2019',
}

local bosses = {
    ['the magister'] = {1, 2, 3}
}

function get_data(boss)
    local found_data = {}
    local hasim, hashcim = false, false
    for i,v in ipairs(bosses[boss]) do
        local l = dataLookup[v]
        local d --= mw.loadData('Module:Top boss killers/'..l)
        d = globalData[l]
        found_data[l] = d[boss]
        if not hasim and d[boss].im then
            hasim = true
        end
        if not hashcim and d[boss].hcim then
            hashcim = true
        end
    end
    return found_data, hasim, hashcim
end

function make_collapsible(data)
    local ret = mw.html.create('div')
    ret:addClass('mw-collapsible mw-collapsed')
        :attr({
            ['data-expandtext'] = 'show more',
            ['data-collapsetext'] = 'hide'
        })
        :tag('div')
            :wikitext(data[1])
        :done()
        :newline()
    local collapsedContent = ret:tag('div')
    collapsedContent:addClass('mw-collapsible-content')
    if data[2] then
        -- NB: # not usable on mw.loadData tables
        local cells = {}
        -- pos, kc, number
        local prev = {-1, -1, -1}
        for i,v in ipairs(data) do
            if v == prev[2] then
                prev[3] = prev[3] + 1
            else
                if prev[1] ~= -1 then
                    table.insert(cells, prev)
                end
                prev = { i, v, 1 }
            end
        end
        table.insert(cells, prev)
        collapsedContentTable = collapsedContent:tag('table')
        collapsedContentTable:addClass('wikitable align-right-1 align-right-2')
        	:tag('tr')
        		:tag('th'):wikitext('Pos'):done()
        		:tag('th'):wikitext('Kills'):done()
        for i,v in ipairs(cells) do
            local str = v[1]
            if v[3] > 1 then
                str = v[1] .. ' (×'..v[3]..')'
            end
            collapsedContentTable:tag('tr')
                :tag('td')
                    :wikitext(str)
                :done()
                :tag('td')
                    :wikitext(v[2])
                :done()
        end
    else
        collapsedContent:wikitext('No additional data to display')
    end
    return ret
end

function make_table(boss, data, hasim, hashcim)
    local t = mw.html.create('table')
    
    t   :addClass('wikitable align-center-1')
        :tag('caption')
            :wikitext('Top boss killers - '..nicename[boss])
        :done()
    local hrow = t:tag('tr')
    hrow:tag('th')
            :wikitext('Data date')
        :done()
        :tag('th')
            :wikitext('Kills')
        :done()
    if hasim then
        hrow:tag('th')
                :wikitext('Kills ([[Ironman Mode|IM]])')
            :done()
    end
    if hashcim then
        hrow:tag('th')
                :wikitext('Kills ([[Ironman Mode|HCIM]])')
            :done()
    end

    for _,_v in ipairs(bosses[boss]) do
        local v = dataLookup[_v]
        local d = data[v]
        local row = t:tag('tr')
        row:tag('td')
                :wikitext(v)
            :done()
            :tag('td')
                :node(make_collapsible(d))
            :done()
        if hasim then
            if d.im then
                row:tag('td')
                    :node(make_collapsible(d.im))
                    :done()
            else
                row:tag('td')
                    :addClass('table-na')
                    :wikitext('No data')
                    :done()
            end
        end
        if hashcim then
            if d.hcim then
                row:tag('td')
                    :node(make_collapsible(d.hcim))
                    :done()
            else
                row:tag('td')
                    :addClass('table-na')
                    :wikitext('No data')
                    :done()
            end
        end
    end

    return t
end

p.get_data = get_data
p.make_table = make_table
p.make_collapsible = make_collapsible


function p.table(frame)
	return p._table(frame:getParent().args)
end


function p._table(args)
    local boss = args[1]
    if type(boss) ~= 'string' then
        return 'Please supply a boss'
    end
    boss = boss:lower()
    local boss_info = bosses[boss]
    if not boss_info then
        return args[1]..' is not a recognised boss'
    end
    if not boss_info[1] then
        return 'No data available for '..args[1]
    end
    
    local d, hasim, hashcim = get_data(boss)
    return make_table(boss, d, hasim, hashcim)
end

return p