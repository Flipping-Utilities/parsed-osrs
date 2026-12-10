-- <nowiki>
-- Draws a Beast of Burden's inventory, with the right number of slots for the familiar.
-- Used by [[Template:Beast of Burden inventory]].
require('strict')
local hasc = require('Module:Paramtest').has_content
local p = {}

local FRAME = 'Beast of Burden inventory interface.png'         -- up to 30 slots (6 rows)
local FRAME_TALL = 'Beast of Burden inventory interface (7 rows).png' -- 31 or 32 slots
local SLOT = 'Beast of Burden inventory slot.png'
local WIDTH, HEIGHT, HEIGHT_TALL = 214, 328, 366
local SLOT_W, SLOT_H = 40, 36
local COLS = { 6, 46, 86, 126, 166 }
local ROWS = { 37, 73, 109, 145, 181, 217, 253 }
local MAX_SLOTS = 32

-- Slot counts from [[Beasts of Burden]]. Keys are lower case.
p.familiars = {
	['thorny snail'] = 3,
	['spirit pack pig (tier 1)'] = 4,
	['spirit pack pig (tier 2)'] = 8,
	['spirit pack pig (tier 3)'] = 22,
	['spirit kalphite'] = 6,
	['bull ant'] = 9,
	['spirit terrorbird'] = 12,
	['war tortoise'] = 18,
	['pack yak'] = 30,
	['pack mammoth'] = 32,
	['jackalope'] = 30,
	['nightmare muspah'] = 32,
	['abyssal parasite'] = 7,
	['abyssal lurker'] = 12,
	['abyssal titan'] = 20,
	['cub worldbearer'] = 12,
	['little worldbearer'] = 14,
	['naïve worldbearer'] = 16,
	['keen worldbearer'] = 18,
	['brave worldbearer'] = 20,
	['brah worldbearer'] = 22,
	['naabe worldbearer'] = 24,
	['wise worldbearer'] = 26,
	['adept worldbearer'] = 28,
	['sachem worldbearer'] = 30,
	['clay familiar (class 1)'] = 1,
	['clay familiar (class 2)'] = 6,
	['clay familiar (class 3)'] = 12,
	['clay familiar (class 4)'] = 18,
	['clay familiar (class 5)'] = 24,
}

local aliases = {
	['naive worldbearer'] = 'naïve worldbearer',
	['terrorbird'] = 'spirit terrorbird',
	['kalphite'] = 'spirit kalphite',
	['yak'] = 'pack yak',
	['mammoth'] = 'pack mammoth',
}

local function slotsFor(familiar)
	local key = mw.ustring.lower(mw.text.trim(familiar or ''))
	key = aliases[key] or key
	return p.familiars[key]
end

local function formatAmount(_x)
	local x = tonumber(_x) or 1
	if x < 100000 then
		return x, 'yellow'
	elseif x < 10000000 then
		return tostring(math.floor(x / 1000)) .. 'K', '#FFFFFF'
	else
		return tostring(math.floor(x / 1000000)) .. 'M', '#01FF80'
	end
end

local function box(left, top, w, h)
	return mw.html.create('div'):css{
		position = 'absolute',
		left = left .. 'px',
		top = top .. 'px',
		width = w .. 'px',
		height = h .. 'px',
	}
end

local function err(msg)
	return '<strong class="error">' .. msg .. '</strong>[[Category:Pages with template errors]]'
end

function p._main(slots, items, align, caption, familiar)
	if slots < 1 or slots > MAX_SLOTS then
		return err('Beast of Burden inventory: the number of slots must be between 1 and ' .. MAX_SLOTS .. '.')
	end
	local tall = slots > 30
	local height = tall and HEIGHT_TALL or HEIGHT

	local outer = mw.html.create('div')
		:addClass('bob-inventory')
		:css{ width = WIDTH .. 'px', margin = '0.5em' }
	if align == 'left' or align == 'right' then
		outer:css('float', align)
	elseif align == 'center' then
		outer:css('margin', '0.5em auto')
	end

	local panel = outer:tag('div'):css{
		position = 'relative',
		width = WIDTH .. 'px',
		height = height .. 'px',
	}
	panel:wikitext(string.format('[[File:%s|%dx%dpx|link=|alt=%s]]',
		tall and FRAME_TALL or FRAME, WIDTH, height,
		hasc(familiar) and (familiar .. ' inventory') or 'Beast of Burden inventory'))

	for i = 1, slots do
		local r = math.floor((i - 1) / 5) + 1
		local c = (i - 1) % 5 + 1
		local x, y = COLS[c], ROWS[r]
		panel:node(box(x, y, SLOT_W, SLOT_H)
			:wikitext(string.format('[[File:%s|%dx%dpx|link=|alt=]]', SLOT, SLOT_W, SLOT_H)))

		local item = items[i]
		if item and hasc(item.name) then
			local cell = box(x, y, SLOT_W, SLOT_H):css{
				display = 'flex',
				['align-items'] = 'center',
				['justify-content'] = 'center',
			}
			if item.noted then
				cell:wikitext(string.format('[[File:Note.png|32x32px|link=%s]]', item.name))
				cell:tag('span')
					:css{ position = 'absolute', left = '10px', top = '7px', ['line-height'] = '0' }
					:wikitext(string.format('[[File:%s.png|21x21px|link=%s]]', item.image, item.name))
			else
				cell:wikitext(string.format('[[File:%s.png|link=%s|32x32px|frameless]]', item.image, item.name))
			end
			if item.quantity > 1 or item.noted then
				local qty, colour = formatAmount(item.quantity)
				cell:tag('span')
					:css{
						position = 'absolute',
						top = '-1px',
						left = '3px',
						color = colour,
						['font-family'] = "'RuneScape Small'",
						['font-size'] = '16px',
						['line-height'] = '1',
						['text-shadow'] = '#000 1px 1px',
						['pointer-events'] = 'none',
					}
					:wikitext(qty)
			end
			panel:node(cell)
		end
	end

	if hasc(caption) then
		outer:tag('div'):addClass('thumbcaption'):wikitext(caption)
	end
	return tostring(outer)
end

-- Table of recognised familiar names and their slot counts, for the documentation.
function p.list()
	local names = {}
	for name in pairs(p.familiars) do table.insert(names, name) end
	table.sort(names, function(a, b)
		if p.familiars[a] ~= p.familiars[b] then return p.familiars[a] < p.familiars[b] end
		return a < b
	end)
	local t = mw.html.create('table'):addClass('wikitable sortable align-right-2')
	t:tag('tr'):tag('th'):wikitext('Familiar'):done():tag('th'):wikitext('Slots')
	for _, name in ipairs(names) do
		local display = mw.ustring.upper(mw.ustring.sub(name, 1, 1)) .. mw.ustring.sub(name, 2)
		t:tag('tr')
			:tag('td'):wikitext('<code>' .. display .. '</code>'):done()
			:tag('td'):wikitext(p.familiars[name])
	end
	return tostring(t)
end

function p.main(frame)
	local args = frame:getParent().args
	local familiar = mw.text.trim(args[1] or '')
	local slots = tonumber(args.slots)
	if not slots then
		slots = slotsFor(familiar)
		if not slots then
			if hasc(familiar) then
				return err('Beast of Burden inventory: unknown familiar "' .. familiar .. '". Check the name against [[Beasts of Burden]], or set slots=.')
			end
			return err('Beast of Burden inventory: give a familiar name as the first parameter, or set slots=.')
		end
	end

	local align = mw.text.trim((args.align or ''):lower())
	local caption = mw.text.trim(args.caption or '')
	local items = {}
	for i = 1, MAX_SLOTS do
		local raw = mw.text.trim(args[i + 1] or '')
		local name, quantity, noted
		if hasc(raw) then
			raw = raw:gsub('[%[%]]', '')
			quantity = tonumber(raw:match('\\(%d+)')) or 1
			noted = raw:match(';n') == ';n'
			name = mw.text.trim(mw.text.split(raw, '[;\\]')[1])
		end
		local img = mw.text.trim(args['image' .. i] or '')
		items[i] = {
			name = name,
			quantity = quantity or 1,
			noted = noted,
			image = hasc(img) and img or name,
		}
	end
	if slots < MAX_SLOTS then
		for i = slots + 1, MAX_SLOTS do
			if hasc(items[i].name) then
				return err('Beast of Burden inventory: ' .. (hasc(familiar) and familiar or 'this familiar') .. ' only has ' .. slots .. ' slots, but more items were given.')
			end
		end
	end
	return p._main(slots, items, align, caption, familiar)
end

return p
-- </nowiki>