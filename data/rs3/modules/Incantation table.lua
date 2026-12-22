local cleanimg = require('Module:Clean image').clean
local p = {}

local excluded_categories = {
    "Category:Future content",
    "Category:Pages using information from game APIs or cache"
}

function endswith(str, suffix)
    return str:sub(- #suffix) == suffix
end

local function suffixWithDungeoneering(str)
    local suffix = " (Dungeoneering)"
    if endswith(str, suffix) then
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

function format_target(target)
    if target == 'single' then
        return '[[File:Ability single-target.png|30px|Single-target ability]] Single-target'
    elseif target == 'multi' then
        return '[[File:Ability multi-target.png|30px|Multi-target ability]] Multi-target'
    elseif target == 'self' then
        return '[[File:Ability self-target.png|30px|Self-target ability]] Self-target'
    elseif target == 'area' then
        return '[[File:Ability area-target.png|30px|Area-target ability]] Area-target'
    end

    return 'N/A'
end

function build_row(tbl, page_name, line)
    local image = ''
    if line.image and line.image:lower() ~= 'no' then
        image = cleanimg { file = line.image, width = 25 }
    end

    local row = tbl:tag('tr')
    --Image
    row:tag('td'):wikitext(image)
    --Page
    row:tag('td'):wikitext('[[' .. page_name .. ']]'):css("text-align", "left")
    --Level
    row:tag('td'):wikitext(line.level)
    --Runes
    row:tag('td'):wikitext(format_cost(line.runes, daemonheim))
    --Target
    row:tag('td'):wikitext(format_target(line.target))
end

function p.main(frame)
    local args = frame:getParent().args
    local daemonheim = (args.daemonheim or ''):lower() == 'yes'

    local runesQuery = { { 'runes', args.rune } }
    if args.rune2 then
        table.insert(runesQuery, { 'runes', args.rune2 })
    end

    if daemonheim then
        table.insert(runesQuery, { 'runes', suffixWithDungeoneering(args.rune) })
    end

    local query = bucket('infobox_incantation')
        .select('page_name', 'level', 'json')
        .where(bucket.Or(runesQuery))
        .orderBy('level', 'asc')
        .limit(5000)

    for _, ex_cat in ipairs(excluded_categories) do
        query.where(bucket.Not(ex_cat))
    end

    local data = query.run()

    if #data == 0 then
        return "No incantations found."
    end

    local tbl = mw.html.create('table')
        :addClass('wikitable sticky-header sortable autosort=2,a align-right-3 align-right-4 align-center-5')
    local header = tbl:tag('tr')
    header:tag('th'):wikitext("Spell"):attr("colspan", 2)
    header:tag('th'):wikitext("Level")
    header:tag('th'):wikitext("[[Runes]]")
    header:tag('th'):wikitext("Target")

    for _, entry in ipairs(data) do
        local spell_data = mw.text.jsonDecode(entry["json"])
        local spell_name = spell_data["name"]

        if not daemonheim or not endswith(spell_name, "Teleport") then
            local page_name = entry.page_name
            build_row(tbl, page_name, spell_data)
        end
    end

    return tbl
end

return p