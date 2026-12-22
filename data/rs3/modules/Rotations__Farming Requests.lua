local p = {}

local rsrandom = require("Module:Rotations/RsRandom")
local lang = mw.getContentLanguage()
local purge = require("Module:Purge")._purge

local runeDate = {
	easy = function(offsetFromNow)
		return rsrandom.runeDate_offset(offsetFromNow)
	end,
	medium = function(offsetFromNow)
		return rsrandom.runeDate_offset(offsetFromNow) - rsrandom.runeDate_offset(offsetFromNow) % 3
	end,
	hard = function(offsetFromNow)
		return rsrandom.runeDate_offset(offsetFromNow) - rsrandom.runeDate_offset(offsetFromNow) % 7
	end,
}

-- gets length of table
local function len(_table)
	local size = 0
	for _ in pairs(_table) do
		size = size + 1
	end
	return size
end

-- import data from data module
local items, npcs
do
	local _data = require("Module:Rotations/Farming Requests/data")
	items = _data.items
	npcs = _data.npcs
	animals = _data.animals

	p.items_map = _data.items_map
	p.npcs_map = _data.npcs_map
	p.animals_map = _data.animals_map

	p.reward_table = _data.reward_table
end

-- get nextInt
function p.get(runedate, n, repeats)
	repeats = repeats or 1
	local seed = runedate * (2 ^ 32) + runedate
	return rsrandom.nextInt(seed, n, repeats)
end

-- npc
function p.easyNpc(offsetFromNow)
	local index = p.get(runeDate.easy(offsetFromNow), len(p.npcs_map.easy))
	return p.npcs_map.easy[index + 1]
end

function p.mediumNpc(offsetFromNow)
	local index = p.get(runeDate.medium(offsetFromNow), len(p.npcs_map.medium))
	return p.npcs_map.medium[index + 1]
end

function p.hardNpc(offsetFromNow)
	local index = p.get(runeDate.hard(offsetFromNow), len(p.npcs_map.hard))
	return p.npcs_map.hard[index + 1]
end

-- breed_rols
local function breed_rolls(difficulty, offsetFromNow)
	local _breed_rolls, _animal
	if difficulty == "medium" then
		_animal = p.mediumAnimal(offsetFromNow)
		_breed_rolls = animals[_animal].mediumQuantity
	elseif difficulty == "hard" then
		_animal = p.hardAnimal(offsetFromNow)
		_breed_rolls = animals[_animal].hardQuantity
	else
		error("Incorrect difficulty at breed_rolls")
	end
	return _breed_rolls
end

-- item
function p.easyItem(offsetFromNow)
	local index = p.get(runeDate.easy(offsetFromNow), len(p.items_map.easy))
	return p.items_map.easy[index + 1]
end

function p.mediumItem_1(offsetFromNow)
	local index = p.get(runeDate.medium(offsetFromNow), len(p.items_map.medium_1))
	return p.items_map.medium_1[index + 1]
end

function p.mediumItem_2(offsetFromNow)
	local _breed_rolls = breed_rolls("medium", offsetFromNow)
	local index = p.get(runeDate.medium(offsetFromNow), len(p.items_map.medium_2), 3 + _breed_rolls)
	return p.items_map.medium_2[index + 1]
end

function p.hardItem_1(offsetFromNow)
	local index = p.get(runeDate.hard(offsetFromNow), len(p.items_map.hard_1))
	return p.items_map.hard_1[index + 1]
end

function p.hardItem_2(offsetFromNow)
	local _breed_rolls = breed_rolls("hard", offsetFromNow)
	local index = p.get(runeDate.hard(offsetFromNow), len(p.items_map.hard_2), 3 + _breed_rolls)
	return p.items_map.hard_2[index + 1]
end

-- animal
function p.easyAnimal(offsetFromNow)
	local index = p.get(runeDate.easy(offsetFromNow), len(p.animals_map.easy), 2)
	return p.animals_map.easy[index + 1]
end

function p.mediumAnimal(offsetFromNow)
	local index = p.get(runeDate.medium(offsetFromNow), len(p.animals_map.medium), 2)
	return p.animals_map.medium[index + 1]
end

function p.hardAnimal(offsetFromNow)
	local index = p.get(runeDate.hard(offsetFromNow), len(p.animals_map.hard), 2)
	return p.animals_map.hard[index + 1]
end

-- copy table
local function copy(t)
	local _temp = {}
	for _, v in ipairs(t) do
		table.insert(_temp, v)
	end
	return _temp
end

-- breed
function p.mediumBreed(offsetFromNow)
	local _breed_rolls = breed_rolls("medium", offsetFromNow)
	local workingList = copy(animals[p.mediumAnimal(offsetFromNow)].breed)
	local breeds = {}

	for i = 1, _breed_rolls do
		local index = p.get(runeDate.medium(offsetFromNow), len(workingList), 2 + i)
		table.insert(breeds, workingList[index + 1])
		table.remove(workingList, index + 1)
	end

	return breeds
end

function p.hardBreed(offsetFromNow)
	local _breed_rolls = breed_rolls("hard", offsetFromNow)
	local workingList = copy(animals[p.hardAnimal(offsetFromNow)].breed)
	local breeds = {}

	for i = 1, _breed_rolls do
		local index = p.get(runeDate.hard(offsetFromNow), len(workingList), 2 + i)
		table.insert(breeds, workingList[index + 1])
		table.remove(workingList, index + 1)
	end

	return breeds
end

-- data
local function dayData(offsetFromNow)
	local data = {
		offset = offsetFromNow,
		runeDate = runeDate.easy(offsetFromNow),
		easy = {
			npc = p.easyNpc(offsetFromNow),
			item = p.easyItem(offsetFromNow),
			animal = p.easyAnimal(offsetFromNow),
		},
		medium = {
			npc = p.mediumNpc(offsetFromNow),
			item1 = p.mediumItem_1(offsetFromNow),
			item2 = p.mediumItem_2(offsetFromNow),
			animal = p.mediumAnimal(offsetFromNow),
			breed = p.mediumBreed(offsetFromNow),
		},
		hard = {
			npc = p.hardNpc(offsetFromNow),
			item1 = p.hardItem_1(offsetFromNow),
			item2 = p.hardItem_2(offsetFromNow),
			animal = p.hardAnimal(offsetFromNow),
			breed = p.hardBreed(offsetFromNow),
		},
	}

	return data
end

-- create table
local function plink(img, args)
	local arguments = args or {}
	-- {page = , link = , note = , pure = }
	local page = arguments.page or img
	local link = arguments.link
	local size = arguments.size or 22
	local pure = arguments.pure or false
	local chathead = ""
	if arguments.chathead then
		chathead = " chathead"
		page = "[[" .. page .. "]]"
	end

	local result = string.format("[[File:%s%s.png|link=%s|x%dpx]]", img, chathead, link or img, size)
	if not pure then
		if not link then
			result = string.format("%s&nbsp;%s", result, page)
		else
			result = string.format("%s&nbsp;[[%s|%s]]", result, link, page)
		end
	end
	return result
end

local function displayBreed(breedList)
	local result = ""
	local vowelCheck = {
		A = true,
		a = true,
		E = true,
		e = true,
		I = true,
		i = true,
		O = true,
		o = true,
		U = true,
		u = true,
	}
	for _, v in ipairs(breedList) do
		result = result .. "A"
		if vowelCheck[string.sub(v, 1, 1)] then
			result = result .. "n"
		end
		result = result .. " " .. v .. ", "
	end
	result = string.sub(result, 1, -3)
	return result
end

local function easyAnimalIcon(_animal)
	local animalIcon
	if _animal == "Chicken" then
		animalIcon = "Common white hen"
	elseif _animal == "Rabbit" then
		animalIcon = "Common brown rabbit"
	elseif _animal == "Chinchompa" then
		animalIcon = "Grey chinchompa"
	else
		error("Incorrect animal icon — easy")
	end
	return animalIcon
end

local function animalIcon(_animal, firstBreed)
	local animalIcon = firstBreed

	if _animal == "Spider" or _animal == "Dragon" or animalIcon == "Carnivorous chinchompa" or animalIcon == "Volatile chinchompa" then
		animalIcon = animalIcon .. " (player-owned farm)"
	elseif _animal == "Sheep" then
		animalIcon = string.gsub(animalIcon, "sheep", "ram")
	end

	return animalIcon
end

function p.farmingRequest(offsetFromNow)
	local data = dayData(offsetFromNow)

	local _note = {
		medium = "",
		hard = "",
	}

	if npcs.medium[data.medium.npc].note then
		_note.medium = mw.getCurrentFrame():extensionTag({
			name = "ref",
			content = npcs.medium[data.medium.npc].note,
			args = {
				name = data.medium.npc,
				group = "fr",
			},
		})
	end
	if npcs.hard[data.hard.npc].note then
		_note.hard = mw.getCurrentFrame():extensionTag({
			name = "ref",
			content = npcs.hard[data.hard.npc].note,
			args = {
				name = data.hard.npc,
				group = "fr",
			},
		})
	end

	local CHATHEAD_SIZE = 50

	local function displayBreedTable(_diff, _animal, _breed)
		local result = ""
		local vowelCheck = {
			A = true,
			a = true,
			E = true,
			e = true,
			I = true,
			i = true,
			O = true,
			o = true,
			U = true,
			u = true,
		}

		if _diff == "easy" then
			result = plink(easyAnimalIcon(_animal), {
				page = "A " .. _animal,
				link = string.match(animals[_animal].name, "%[%[([^|]*)"),
			})
		elseif _diff == "medium" or _diff == "hard" then
			for _, v in ipairs(_breed) do
				local breedText = "A"
				if vowelCheck[string.sub(v, 1, 1)] then
					breedText = breedText .. "n"
				end
				breedText = breedText .. " " .. v

				result = result
					.. plink(
						animalIcon(_animal, v),
						{ page = breedText, link = string.match(animals[_animal].name, "%[%[([^|]*)") }
					)
					.. "<br/>"
			end
			result = string.sub(result, 1, -6)
		else
			error("Incorrect difficulty — displayBreedTable()")
		end
		return result
	end

	local t = mw.html.create("table")

	t:addClass("wikitable")

	for _, diff in ipairs({ "easy", "medium", "hard" }) do
		t:tag("tr")
			:tag("th")
			:wikitext(lang:ucfirst(diff) .. " Requests")
			:attr("colspan", 4)
			:css("text-align", "left")
			:done()
			:done()

		local tr = mw.html.create("tr")

		tr:tag("td")
			:wikitext(
				plink(
					data[diff].npc .. (data[diff].npc == "Harpoon" and " (Deep Sea Fishing)" or ""),
					{ pure = true, chathead = true, size = CHATHEAD_SIZE }
				)
			)
			:attr("rowspan", 2)
			:done()
			:tag("td")
			:wikitext(
				string.format(
					"[[%s]]",
					data[diff].npc == "Harpoon" and data[diff].npc .. " (Deep Sea Fishing)|" .. data[diff].npc
						or data[diff].npc
				)
			)
			:done()

		if diff == "easy" then
			tr:tag("td")
				:wikitext(
					string.format(
						"Requested:<br/>%s ×&nbsp;%d",
						plink(data[diff].item, { page = items[diff][data[diff].item].name }),
						items[diff][data[diff].item].quantity
					)
				)
				:attr("rowspan", 2)
				:done()
		else
			tr:tag("td")
				:wikitext(
					string.format(
						"Requested:<br/>%s ×&nbsp;%d<br/>%s ×&nbsp;%d",
						plink(data[diff].item1, { page = items[diff .. "_1"][data[diff].item1].name }),
						items[diff .. "_1"][data[diff].item1].quantity,
						plink(data[diff].item2, { page = items[diff .. "_2"][data[diff].item2].name }),
						items[diff .. "_2"][data[diff].item2].quantity
					)
				)
				:attr("rowspan", 2)
				:done()
		end

		tr:tag("td")
			:wikitext(
				string.format(
					"One of the following animals:<br/>%s",
					displayBreedTable(diff, data[diff].animal, data[diff].breed)
				)
			)
			:attr("rowspan", 2)
			:done()

		t:node(tr)

		local tr = mw.html.create("tr")
		tr:tag("td")
			:wikitext(
				string.format(
					"Reward:<br/>%s%s ×&nbsp;%d",
					plink(
						npcs[diff][data[diff].npc]._reward,
						{ page = npcs[diff][data[diff].npc].reward  }
					),
					_note[diff] or "",
					npcs[diff][data[diff].npc].quantity
				)
			)
			:done()
			:done()
		t:node(tr)
	end

	return string.format(
		"''Here are the [[farming requests]] for %s ([[Runedate]] %s).''<sup>%s</sup>",
		lang:formatDate("[[j F]] [[Y]]", string.format("+%s day", data.offset)),
		data.runeDate,
		tostring(purge())
		) ..
	    tostring(t) ..
		mw.getCurrentFrame():extensionTag({
			name = "references",
			args = {
				group = "fr",
			},
		})
end

-- today
function p.main(frame)
	local args = frame:getParent().args
	local o = args[1] or 0
	return p._main(o)
end

function p._main(offsetFromNow)
	return p.farmingRequest(offsetFromNow)
end

-- future
local function searchFuture(item_list, number, limit)
	local futureList = {}

	local offsetIterate = 0
	local currentRuneDate = runeDate.easy(0)

	while len(futureList) < number do
		local baseEasyRuneDate = runeDate.easy(offsetIterate)
		local baseMediumRuneDate = baseEasyRuneDate - baseEasyRuneDate % 3
		local baseHardRuneDate = baseEasyRuneDate - baseEasyRuneDate % 7

		local easyReward = npcs.easy[p.easyNpc(baseEasyRuneDate - currentRuneDate)]._reward
		local mediumReward = npcs.medium[p.mediumNpc(baseMediumRuneDate - currentRuneDate)]._reward
		local hardReward = npcs.hard[p.hardNpc(baseHardRuneDate - currentRuneDate)]._reward

		for _, item in pairs(item_list) do
			if item == easyReward then
				table.insert(futureList, { baseEasyRuneDate - currentRuneDate, "easy" })
			end

			if item == mediumReward then
				table.insert(futureList, { baseMediumRuneDate - currentRuneDate, "medium" })
			end

			if item == hardReward then
				table.insert(futureList, { baseHardRuneDate - currentRuneDate, "hard" })
			end
		end

		local function removeDuplicate(t)
			local list = {}
			local results = {}
			for _, innerTable in ipairs(t) do
				local serialized = table.concat(innerTable, "\x1f")
				if not list[serialized] then
					table.insert(results, innerTable)
					list[serialized] = true
				end
			end

			return results
		end
		futureList = removeDuplicate(futureList)

		offsetIterate = offsetIterate + 1
		if offsetIterate > limit then
			break
		end
	end

	return futureList
end

local function makeFutureRow(val)
	local tr = mw.html.create("tr")

	local offset = val[1]
	local difficulty = val[2]

	local _npc = p[difficulty .. "Npc"](offset)

	local easyItem, item1, item2
	local note = ""

	if difficulty == "easy" then
		easyItem = p.easyItem(offset)
	else
		item1 = p[difficulty .. "Item_1"](offset)
		item2 = p[difficulty .. "Item_2"](offset)
		if npcs[difficulty][_npc].note then
			note = mw.getCurrentFrame():extensionTag({
				name = "ref",
				content = npcs[difficulty][_npc].note,
				args = {
					name = _npc,
					group = "fr",
				},
			})
		end
	end

	local difficultyEndModifier = 0
	if difficulty == "medium" then
		difficultyEndModifier = 2
	elseif difficulty == "hard" then
		difficultyEndModifier = 6
	end

	tr:tag("td")
		:wikitext(runeDate.easy(offset))
		:done()
		:tag("td")
		:wikitext(lang:formatDate("j F Y", string.format("%s day", offset)))
		:done()
		:tag("td")
		:wikitext(lang:formatDate("j F Y", string.format("%s day", offset + difficultyEndModifier)))
		:done()
		:tag("td")
		:wikitext(lang:ucfirst(difficulty))
		:done()
		:tag("td")
		:wikitext(plink(_npc .. (_npc == "Harpoon" and " (Deep Sea Fishing)" or ""), { page = _npc, chathead = true }))
		:done()
		:tag("td")
		:addClass("table-bg-green")
		:wikitext(
			string.format(
				"%s%s ×&nbsp;%d",
				plink(npcs[difficulty][_npc]._reward, { page = npcs[difficulty][_npc].reward }),
				note or "",
				npcs[difficulty][_npc].quantity
			)
		)
		:done()

	if difficulty == "easy" then
		tr:tag("td")
			:wikitext(
				string.format(
					"%s ×&nbsp;%d",
					plink(easyItem, { page = items.easy[easyItem].name }),
					items.easy[easyItem].quantity
				)
			)
			:done()
			:tag("td")
			:addClass("table-na")
			:wikitext("N/A")
			:done()
			:tag("td")
			:wikitext(
				plink(
					easyAnimalIcon(p.easyAnimal(offset)),
					{ page = p.easyAnimal(offset), link = p.easyAnimal(offset) .. " (player-owned farm)" }
				)
			)
			:done()
			:tag("td")
			:addClass("table-na")
			:wikitext("N/A")
			:done()
	else
		local _animal = p[difficulty .. "Animal"](offset)
		local _breed = p[difficulty .. "Breed"](offset)

		tr:tag("td")
			:wikitext(
				string.format(
					"%s ×&nbsp;%d",
					plink(item1, { page = items[difficulty .. "_1"][item1].name }),
					items[difficulty .. "_1"][item1].quantity
				)
			)
			:done()
			:tag("td")
			:wikitext(
				string.format(
					"%s ×&nbsp;%d",
					plink(item2, { page = items[difficulty .. "_2"][item2].name }),
					items[difficulty .. "_2"][item2].quantity
				)
			)
			:done()
			:tag("td")
			:wikitext(plink(animalIcon(_animal, _breed[1]), {
				page = _animal,
				link = _animal .. " (player-owned farm)",
			}))
			:done()
			:tag("td")
			:wikitext(displayBreed(_breed))
			:done()
	end

	return tr
end

function p.future(frame)
	local args = frame:getParent().args
	local item = args.item
	if not item then
		item = mw.title.getCurrentTitle().text
	end
	local item_list = mw.text.split(item, ",%s*")
	return p._future(item_list, tonumber(args.number), tonumber(args.limit))
end

function p._future(item_list, number, limit)
	if not number then
		number = 5
	end

	if not limit then
		limit = 500
	end

	local unrecognised_item = ""
	for _, item in ipairs(item_list) do
		if not p.reward_table.easy[item] and not p.reward_table.medium[item] and not p.reward_table.hard[item] then
			unrecognised_item = unrecognised_item
				.. "Unrecognised item ''"
				.. item
				.. "''. Please enter the item name exactly.<br>"
		end
	end
	if unrecognised_item ~= "" then
		return unrecognised_item:sub(1, -5)
	end

	local item_string = ""
	for i, v in ipairs(item_list) do
		item_string = item_string .. "[[" .. v .. "]]"

		local item_note = npcs.medium[p.reward_table.medium[v]] or npcs.hard[p.reward_table.hard[v]]
		if item_note then
			item_note = item_note.note
		end
		if item_note then
			local item_npc = p.reward_table.medium[v] or p.reward_table.hard[v]
			item_string = item_string
				.. mw.getCurrentFrame():extensionTag({
					name = "ref",
					content = item_note,
					args = {
						name = item_npc,
						group = "fr",
					},
				})
		end
		if len(item_list) == 2 and i == 1 then
			item_string = item_string .. " and "
		elseif i == len(item_list) - 1 then
			item_string = item_string .. ", and "
		else
			item_string = item_string .. ", "
		end
	end
	item_string = item_string:sub(1, -3)

	local futureList = searchFuture(item_list, number, limit)

	local t = mw.html.create("table")
	t:addClass("wikitable")
		:tag("tr")
		:tag("th")
		:wikitext("[[Runedate]]")
		:done()
		:tag("th")
		:wikitext("Start date")
		:done()
		:tag("th")
		:wikitext("End date")
		:done()
		:tag("th")
		:wikitext("Difficulty")
		:done()
		:tag("th")
		:wikitext("NPC")
		:done()
		:tag("th")
		:wikitext("Reward")
		:done()
		:tag("th")
		:wikitext("Request item 1")
		:done()
		:tag("th")
		:wikitext("Request item 2")
		:done()
		:tag("th")
		:wikitext("Request [[Animals#Manor Farm|animal]]")
		:done()
		:tag("th")
		:wikitext("Request breed")
		:done()
		:done()

	for _, val in pairs(futureList) do
		t:node(makeFutureRow(val))
	end

	local be_string = "are"
	if len(item_list) == 1 then
		be_string = "is"
	end

	return string.format(
		"This table shows up to %d upcoming dates<sup>%s</sup> within the next %d days on which %s %s available as a reward for completing [[Farming requests]].",
		number,
		tostring(purge()),
		limit,
		item_string,
		be_string) ..
		tostring(t) ..
		mw.getCurrentFrame():extensionTag({
			name = "references",
			args = {
				group = "fr",
			},
		})
end

-- -- debug
-- local function debugMakeRow(offsetFromNow)
-- 	local tr = mw.html.create("tr")
-- 	tr:tag("td")
-- 		:wikitext(runeDate.easy(offsetFromNow))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(p.easyNpc(offsetFromNow))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(p.easyItem(offsetFromNow))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(p.easyAnimal(offsetFromNow))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(p.mediumNpc(offsetFromNow))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(p.mediumItem_1(offsetFromNow))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(p.mediumItem_2(offsetFromNow))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(p.mediumAnimal(offsetFromNow))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(table.concat(p.mediumBreed(offsetFromNow), ", "))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(p.hardNpc(offsetFromNow))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(p.hardItem_1(offsetFromNow))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(p.hardItem_2(offsetFromNow))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(p.hardAnimal(offsetFromNow))
-- 		:done()
-- 		:tag("td")
-- 		:wikitext(table.concat(p.hardBreed(offsetFromNow), ", "))
-- 		:done()
-- 	return tr
-- end

-- function p.debug(offsetFromNow)
-- 	local t = mw.html.create("table")
-- 	t:addClass("wikitable")
-- 		:tag("tr")
-- 		:tag("th")
-- 		:wikitext("runeDate")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Easy NPC")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Easy Item")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Easy Animal")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Medium NPC")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Medium Item 1")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Medium Item 2")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Medium Animal")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Medium Breed")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Hard NPC")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Hard Item 1")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Hard Item 2")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Hard Animal")
-- 		:done()
-- 		:tag("th")
-- 		:wikitext("Hard Breed")
-- 		:done()
-- 		:done()

-- 	for i = 0, -42, -1 do
-- 		t:node(debugMakeRow(i))
-- 	end
-- 	return t
-- end

return p