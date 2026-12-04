local p = {}
local hc = require('Module:Paramtest').has_content
local l = mw.getContentLanguage()
local e = require('Module:ExchangeLite').price

local metals = {
	bronze = { l = 1, ha = 20, la = 13 },
	iron = { l = 10, ha = 65, la = 43 },
	steel = { l = 20, ha = 240, la = 160, t = true },
	mithril = { l = 30, ha = 600, la = 400, t = true },
	adamant = { l = 40, ha = 2000, la = 1333, t = true },
	rune = { l = 50, ha = 8000, la = 5333, t = true },
	orikalkum = { l = 60, ha = 25000, la = 16666 },
	necronium = { l = 70, ha = 75000, ha2 = 25000, la = 50000, la2 = 16666 },
}

local sizes = {
	tiny = 1,
	small = 2,
	medium = 3,
	large = 4,
	huge = 5,
}
local types = {
	bladed = true,
	blunt = true,
	plated = true,
	spiky = true,
}

local replacements = {
	tiny = { bladed = { 'hatchet' }, blunt = { 'mace' }, plated = { 'med helm', 'gauntlets', 'armoured boots' }, spiky = { 'dagger', 'claws', 'hasta', 'sword' } },
	small = { bladed = { 'scimitar', 'longsword' }, blunt = {}, plated = { 'square shield', 'full helm' }, spiky = { 'pickaxe' } },
	medium = { bladed = { 'battleaxe', '2h sword' }, blunt = { 'warhammer' }, plated = { 'plateskirt', 'platelegs', 'kiteshield' }, spiky = { 'spear' } },
	large = { bladed = {}, blunt = {}, plated = {}, spiky = {} },
	huge = { bladed = { 'halberd' }, blunt = {}, plated = { 'platebody' }, spiky = {} },
}

local replacements_rune = {
	tiny = { bladed = { 'hatchet' }, blunt = { 'mace' }, plated = { 'med helm', 'gauntlets', 'armoured boots' }, spiky = { 'dagger', 'claws', 'hasta', 'sword', '2h crossbow' } },
	small = { bladed = {}, blunt = {}, plated = {}, spiky = {} },
	medium = { bladed = { 'scimitar', 'longsword' }, blunt = { 'warhammer' }, plated = { 'full helm', 'square shield' }, spiky = { 'spear', 'pickaxe' } },
	large = { bladed = { 'battleaxe', '2h sword' }, blunt = {}, plated = { 'chainbody', 'plateskirt', 'platelegs', 'kiteshield' }, spiky = {} },
	huge = { bladed = { 'halberd' }, blunt = {}, plated = { 'platebody' }, spiky = {} },
}

function append(t, t2)
	for i, v in ipairs(t2) do
		table.insert(t, v)
	end
end

function _nocoins(n)
	if type(n) == 'string' then
		n = tonumber(n:gsub(',', ''))
	end
	local r = mw.html.create('span')
	r:addClass('coins')
		:wikitext(l:formatNum(n))
		:wikitext(' coins')
	if n > 0 then
		r:addClass('coins-pos')
	elseif n < 0 then
		r:addClass('coins-neg')
	end
	return tostring(r)
end

function nocoins(n)
	return '{{NoCoins|' .. n .. '|c}}'
end

function p.main(frame)
	local args = frame:getParent().args
	return frame:preprocess(p._main(args[1], args.note, args.nodrop))
end

function p._main(name, note, nodrop)
	if not name then
		name = mw.title.getCurrentTitle().text
	end
	local lc = l:lc(name)
	local size, stype, metal = unpack(mw.text.split(lc, ' '))

	if not (sizes[size] and types[stype] and metals[metal]) then
		return 'Invalid salvage name "' .. name .. '"; expects <tiny|small|medium|large|huge> <bladed|blunt|plated|spiky> <bronze|iron|steel|adamant|rune|orikalkum> salvage'
	end
	local minf = metals[metal]
	local lcuc = l:ucfirst(lc)
	--[=[
	local ret = {
		"'''", lcuc, "''' is a [[salvage]] item introduced with the [[Mining and Smithing rework]]. Salvage has no use other than [[disassemble|disassembly]], [[High Level Alchemy|alchemy]], or trading.",
		'\n\n',
		lcuc, ' is worth ',nocoins(sizes[size] * minf.v), ' in high level alchemy.'
	}
]=] --
	local ret = {
		"'''", lcuc, "''' is a type of [[salvage]]. It may be [[disassemble|disassembled]], [[High Level Alchemy|alchemised]], or traded.",
		'\n\nWhen dropped by a monster, it can be alchemised in [[Low Level Alchemy|low alch mode]] by a [[spring cleaner 2000]] or higher at the cost of a [[spring]] (',
		nocoins(sizes[size] * minf.la + (minf.la2 or 0) - e('Spring')), ' profit); alternatively it can be disassembled in disassembly mode for free by a [[spring cleaner 3000]] or higher. Because it does not use a spring, automatic disassembly does not advance the spring cleaner towards its next upgrade. Dismantle mode does not work on salvage items.'
	}
	--[=[
	if metal == 'orikalkum' then
		ret = {
			"'''", lcuc, "''' ",  ' is ', " a [[salvage]] item introduced with the second [[Mining and Smithing beta]]. Salvage has no use other than [[disassemble|disassembly]], [[High Level Alchemy|alchemy]], or trading.",
			'\n\n',
			lcuc, ' is ' ,'worth ',nocoins(sizes[size] * minf.v), ' in high level alchemy.'
		}
		append(ret, {'\n\nAlthough orikalkum salvage was not obtainable by any means in the beta, the items were listed in the game cache as a placeholder in the event that drops of this value were to be released. Orikalkum salvage was not included in the final release of the [[Mining and Smithing rework]].'})
		if hc(note) then
			append(ret, {'\n\n', note})
		end
	else
		append(ret, {
			' When dropped by a monster, it can automatically be alchemised by a [[spring cleaner 2000]] or higher at the cost of a [[spring]] (',
			nocoins(sizes[size] * minf.v - e('Spring')), ' profit); alternatively it can be automatically disassembled for free by a [[spring cleaner 3000]] or higher. Because it does not use a spring, automatic disassembly does not advance the spring cleaner towards its next upgrade. Dismantle mode does not work on salvage items.'
		})
	end
]=] --
	local repl
	if metal == 'rune' then
		repl = replacements_rune
	else
		repl = replacements
	end
	repl = repl[size][stype]
	if metal ~= 'orikalkum' and metal ~= 'necronium' and #repl > 0 then
		local repl2 = {}
		table.sort(repl)
		for i, v in ipairs(repl) do
			local x = ''
			if v == 'halberd' then
				x = ' (2 salvage per halberd)'
			end
			table.insert(repl2, string.format('\n* [[%s %s]]%s', l:ucfirst(metal), v, x))
		end
		append(ret, {
			'\n\nWhen the [[Mining and Smithing rework]] launched, the following items on monster drop tables were replaced with ', lc, ':', table.concat(repl2, '')
		})
	end

	if minf.t then
		append(ret, {
			'\n\n', lcuc, ' can also be bought from [[Elof]] for ', sizes[size] * 10, ' [[', metal, ' item token]]s.'
		})
	end

	if nodrop == nil then
		append(ret, {
			'\n\n==Drop sources==',
			'\n{{Drop sources|', lcuc, '}}'
		})
	end

	append(ret, {
		'\n\n==Disassembly==',
		'\n{{Disassembly',
		'\n|level=', minf.l,
		'\n|category=', size, ' ', stype, ' salvage',
		'\n}}'
	})
	mw.logObject(ret)
	return table.concat(ret, '')
end

return p