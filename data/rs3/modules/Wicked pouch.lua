-- <nowiki>
local p = {}
local cleanimage = require("Module:Clean image").clean
local currency = require("Module:Currency")._amount
local geprice = require("Module:Exchange")._price
local lang = mw.language.getContentLanguage()
local arr = require('Module:Array')

local energies = {
    ['air rune'] = 1,
    ['mind rune'] = 1,
    ['water rune'] = 1,
    ['earth rune'] = 1,
    ['fire rune'] = 1,
    ['body rune'] = 1,
    ['lava rune'] = 6,
    ['mud rune'] = 6,
    ['mist rune'] = 6,
    ['dust rune'] = 6,
    ['smoke rune'] = 6,
    ['steam rune'] = 6,
    ['chaos rune'] = 7,
    ['death rune'] = 16,
    ['astral rune'] = 17,
    ['cosmic rune'] = 18,
    ['law rune'] = 30,
    ['nature rune'] = 30,
    ['soul rune'] = 30,
    ['blood rune'] = 40,
    ['time rune'] = 50,
}

local function coins(amount)
    return currency(amount, "coins")
end

local function runeReqToCost(runes)
    local cost = 0

    for _, rune in ipairs(runes or {}) do
        local energy = energies[string.lower(rune.name or '')]
        if energy then
            cost = cost + energy * rune.qty
        end
    end

    return cost
end

local function format_cost(runes)
    local rune_pics = '<span style="white-space:nowrap">'
    for _, rune in ipairs(runes or {}) do
        rune_pics = rune_pics .. string.format('<sup>%d</sup>[[File:%s.png|20px|%s|link=%s]]', rune.qty, rune.name, rune.name, rune.name)
    end
    return rune_pics .. '</span>'
end

function p.runes()
    -- create sortable table
    local sortedEnergies = {}
    for rune, energy in pairs(energies) do
        table.insert(sortedEnergies, { rune = rune, energy = energy })
    end
    table.sort(sortedEnergies, function(a, b)
        if a.energy ~= b.energy then
            return a.energy < b.energy
        else
            return a.rune < b.rune
        end
    end)

    local ret = mw.html.create("table")
        :addClass("wikitable sortable")
        :tag("tr")
        :tag("th"):wikitext("Rune"):done()
        :tag("th"):wikitext("Energy"):done()
        :tag("th"):wikitext("Amount needed"):done()
        :tag("th"):wikitext("Cost"):done()
        :done()

    for _, data in pairs(sortedEnergies) do
        local name = lang:ucfirst(data.rune)
        local num = math.floor(10000 / data.energy)
        ret
            :tag("tr")
            :tag("td"):wikitext("[[File:" .. name .. ".png|link=" .. name .. "]] [[" .. name .. "]]"):done()
            :tag("td"):wikitext(tostring(data.energy)):done()
            :tag("td"):wikitext(lang:formatNum(num)):done()
            :tag("td"):wikitext(coins(geprice(name) * num)):done()
            :done()
    end

    return ret
end

function p.spells()
    local spellbooks = {
        normal = {},
        ancient = {},
        seren = {},
        lunar = {}
    }
    local outputs = {
        { title = "Standard spellbook", spellbook = spellbooks.normal },
        { title = "Ancient Magicks", spellbook = spellbooks.ancient },
        { title = "Seren spells", spellbook = spellbooks.seren },
        { title = "Lunar spells", spellbook = spellbooks.lunar },
    }

	-- TODO MUDSCAPE BUCKET IMPORTANT
	-- This has not been thoroughly tested for partiy because Infobox Spell format changed
	-- between dev and prod and I didn't want to manually copy over every spell page change.
	local bucket_data = bucket('infobox_spell')
		.select('page_name', 'json', 'is_members_only', 'Category:Seren spells')
		.where(bucket.Not({'Category:Removed spells'}))
		.where(bucket.Not({'Category:Future content'}))
		.where(bucket.Not({'Category:Pages using information from game APIs or cache'}))
		.where(bucket.Not({'Category:Enchant Crossbow Bolt'}))
		.where(bucket.Not({'Category:Senntisten spells'}))
		.run()
    
    for _, data in ipairs(bucket_data) do
    	local spell_data = mw.text.jsonDecode(data["json"])
	
	    local infobox = {
	        page = data["page_name"],
	        name = spell_data["name"],
	        image = spell_data["image"],
	        runes = spell_data["runes"],
	        type = spell_data["type"],
	        level = spell_data["level"],
	        members = data["members"],
	        spellbook = spell_data["spellbook"],
	        description = spell_data["description"],
	        exp = spell_data["exp"],
	        damage = spell_data["damage"],
	        seren = data["Category:Seren spells"],
	    }
        local runes = infobox.runes
        local level = infobox.level
        local book = string.lower(infobox.spellbook or "")
        local image = infobox.image or ""
        local spellbook

        if book == "standard" then
            spellbook = spellbooks.normal
        elseif infobox.seren == true then
            spellbook = spellbooks.seren
        elseif book == "ancient" then
            spellbook = spellbooks.ancient
        elseif book == "lunar" then
            spellbook = spellbooks.lunar
        end

        if spellbook then
            -- NOTE: assume all spells have either a bare magic level or an implied 1 plus other reqs
            --       if this assumption fails (e.g. some spells include {{Skillreq|Magic|#}}), will
            --       need to explicitly parse out the magic req in the `level' var below instead
            local link = infobox.page
            image = cleanimage { file = image, width = 25, link = link }
            local name = infobox.name or infobox.page
            level = tonumber(level) or 1
            local runicCost = runeReqToCost(runes)

            table.insert(spellbook, { link = link, image = image, name = name, level = level, runes = runes, runicCost = runicCost })
        end
    end

    local ret = mw.html.create("")
    for _, output in ipairs(outputs) do
        ret:tag("h3"):wikitext(output.title):done()
        local spelltable = ret:tag("table")
            :addClass("wikitable sortable")
            :tag("tr")
            :tag("th"):attr("colspan", "2"):wikitext("Spell"):done()
            :tag("th"):wikitext("[[File:Magic-icon.png|21x21px|link=Magic]] level"):done()
            :tag("th"):addClass("unsortable"):wikitext("Runes"):done()
            :tag("th"):wikitext("Runic energy cost"):done()
            :done()

        -- sort spellbook by magic level and then name
        table.sort(output.spellbook, function(a, b)
            if a.level ~= b.level then
                return a.level < b.level
            else
                return a.name < b.name
            end
        end)

        for _, spell in ipairs(output.spellbook) do
            spelltable
                :tag("tr")
                :tag("td"):attr("data-sort-value", spell.name):wikitext(spell.image):done()
                :tag("td"):wikitext("[[" .. spell.link .. "|" .. spell.name .. "]]"):done()
                :tag("td"):wikitext(tostring(spell.level)):done()
                :tag("td"):wikitext(format_cost(spell.runes)):done()
                :tag("td"):wikitext(spell.runicCost):done()
                :done()
        end

        spelltable:done()
    end

    return ret
end

return p
-- </nowiki>