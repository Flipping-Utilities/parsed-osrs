-- <nowiki>
local Experience = require("Module:Experience")
local lang = mw.getContentLanguage()

local p = {}

-- urn data
local urns = {
	--  { PAGENAME, teleport xp }
        { 'Decorated cooking urn', 1547.5 },
        { 'Decorated divination urn', 1900 },
        { 'Decorated farming urn', 1400 },
        { 'Decorated fishing urn', 1900 },
        { 'Decorated hunter urn', 1600 },
        { 'Decorated mining urn', 625 },
        { 'Decorated runecrafting urn', 1400 },
        { 'Decorated smithing urn', 400 },
        { 'Decorated woodcutting urn', 1900 },
        { 'Infernal urn', 1875 },
    }

-- parse input value into both the level and xp
function level(v)
    v = tonumber(v)
    if v <= 120 then
        return v, Experience.xp_at_level({args = { v } })
    else
        return Experience.level_at_xp({args = { v } }), v
    end
end

-- how many urns are needed
-- returns urns needed, urns needed with enhancer
function urns_needed(xp_needed, xp_per_urn)
    return math.ceil(xp_needed / (xp_per_urn*6)), math.ceil(xp_needed / ( xp_per_urn * 6 * 1.25/1.2))
end

function round(x)
	return lang:formatNum(math.floor(x * 10)/10)
end

function plink(x)
	return string.format('[[File:%s.png|link=%s]] [[%s]]', x, x, x)
end





function p.main(frame)
    local args = frame:getParent().args
    return p._main(args)
end

function p._main(args)
    local curr_level, curr_xp, goal_level, goal_xp, need_xp
    
    curr_level, curr_xp = level(args.current)
    goal_level, goal_xp = level(args.goal)
    
    if goal_xp < curr_xp then
        return "You already have your goal!"
    end
    
    need_xp = goal_xp - curr_xp
    
    local table = mw.html.create('table')
    table:addClass('wikitable sortable align-right-2 align-right-3 align-right-4')
    table:tag('tr')
            :tag('th')
                :wikitext('Urn')
            :done()
            :tag('th')
                :wikitext('Total XP each<br />(enhancer)')
            :done()
            :tag('th')
                :wikitext('Total needed')
            :done()
            :tag('th')
                :wikitext('Total needed<br />with enhancer')
            :done()
        :done()
    
    for i,v in ipairs(urns) do
        local urns_req, urns_req_enhancer = urns_needed(need_xp, v[2])
        table:tag('tr')
                :tag('td')
                    :wikitext(plink(v[1]))
                    :attr('data-sort-value', i)
                :done()
                :tag('td')
                    :wikitext(round(v[2]*6) .. '<br />('..round(v[2]*6*1.25/1.2)..')')
                    :attr('data-sort-value', v[2]*6)
                :done()
                :tag('td')
                    :wikitext(round(urns_req))
                    :attr('data-sort-value', urns_req)
                :done()
                :tag('td')
                    :wikitext(round(urns_req_enhancer))
                    :attr('data-sort-value', urns_req_enhancer)
                :done()
            :done()
    end
    return table
end



return p

--</nowiki>