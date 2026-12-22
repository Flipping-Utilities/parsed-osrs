local cleanimg = require('Module:Clean image').clean
local p = {}

local function suffixWithDungeoneering(str)
    local suffix = " (Dungeoneering)"
    local sub = string.sub(str, - #suffix)
    if sub == suffix then
        return str
    else
        return str .. suffix
    end
end

local function format_cost(runes, daemonheim)
    local rune_pics = '<span style="white-space:nowrap">'
    for _, rune in ipairs(runes) do
        local name = daemonheim and suffixWithDungeoneering(rune.name) or rune.name
        rune_pics = rune_pics .. string.format('<sup>%d</sup>[[File:%s.png|20px|%s|link=%s]]', rune.qty, name, name, name)
    end
    return rune_pics .. '</span>'
end

local function format_spellbook(spellbook)
    if spellbook == 'standard' then
        return '[[Standard spells|Standard]]'
    elseif spellbook == 'lunar' then
        return '[[Lunar spells|Lunar]]'
    elseif spellbook == 'ancient' then
        return '[[Ancient Magicks|Ancient]]'
    elseif spellbook == 'daemonheim' then
        return '[[Dungeoneering/Magic|Daemonheim]]'
    elseif spellbook == 'all' then
        return 'All'
    elseif spellbook == nil then
        return 'N/A'
    else
        return 'Unknown'
    end
end

local function format_spelltype(type)
    if type == 'combat' then
        return '[[Combat spells|Combat]]'
    elseif type == 'teleport' then
        return '[[Teleport spells|Teleport]]'
    elseif type == 'skilling' then
        return '[[Skilling spells|Skilling]]'
    elseif type == 'lodestone' then
        return '[[Lodestone Network|Lodestone teleport]]'
    elseif type == 'misc' then
        return 'Miscellaneous'
    else
        return nil
    end
end

function p.main(frame)
    local args = frame:getParent().args
    local members = (args.members or ''):lower()
    local removed = (args.removed or ''):lower() == 'yes'
    local daemonheim = (args.daemonheim or ''):lower() == 'yes'

    local category = "Category:Spells"
    if members == 'no' then
        category = "Category:Free-to-play spells"
    elseif members == 'yes' then
        category = "Category:Members' spells"
    end

    local query = bucket('infobox_spell')
        .select('page_name', 'level', 'json')
        .where(category)
        .where(bucket.Not("Category:Future content"))
        .where(bucket.Not("Category:Pages using information from game APIs or cache"))
        .orderBy('level', 'asc')
        .limit(5000)

    --This should be removed after all usages are updated to use the full name
    --Add the word 'rune' at the end if its not already there
    if args.rune then
        if not string.match(args.rune, ' rune$') then
            args.rune = args.rune .. ' rune'
        end
    end
    if args.rune2 then
        if not string.match(args.rune2, ' rune$') then
            args.rune2 = args.rune2 .. ' rune'
        end
    end
    --end removal section

    local runesQuery = { { 'runes', args.rune } }

    if args.rune2 then
        table.insert(runesQuery, { 'runes', args.rune2 })
    end

    if daemonheim then
        table.insert(runesQuery, { 'runes', suffixWithDungeoneering(args.rune) })
        query.where("Category:Dungeoneering spells")
    end

    query.where(bucket.Or(runesQuery))

    if removed then
        query.where("Category:Removed spells")
    else
        query.where(bucket.Not("Category:Removed spells"))
    end

    local data = query.run()

    if #data == 0 then
        return "No spells are found."
    end

    local tbl = mw.html.create('table')
        :addClass('wikitable sticky-header sortable autosort=2,a')
        :css { ['text-align'] = 'right' }
    local header = tbl:tag('tr')
    header:tag('th'):wikitext("Spell"):attr("colspan", 2)
    header:tag('th'):wikitext("Level")
    header:tag('th'):wikitext("[[Runes]]")
    if not daemonheim then
        header:tag('th'):wikitext("[[Spellbook]]")
    end
    header:tag('th'):wikitext("Spell type")

    for _, entry in ipairs(data) do
        local line = mw.text.jsonDecode(entry.json)
        local image = ''
        if line.image and line.image:lower() ~= 'no' then
            image = cleanimg { file = line.image, width = 25 }
        end

        local row = tbl:tag('tr')
        --Image
        row:tag('td'):wikitext(image)
        --Page
        row:tag('td'):wikitext('[[' .. entry.page_name .. ']]'):css("text-align", "left")
        --Level
        row:tag('td'):wikitext(line.level)
        --Runes
        row:tag('td'):wikitext(format_cost(line.runes, daemonheim))

        --Spellbook
        if not daemonheim then
            row:tag('td'):wikitext(format_spellbook(line.spellbook))
        end

        --Spell type
        row:tag('td'):wikitext(format_spelltype(line.type))
    end

    return tbl
end

return p