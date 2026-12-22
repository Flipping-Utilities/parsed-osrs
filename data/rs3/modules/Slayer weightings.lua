local Paramtest = require( 'Module:Paramtest' )
local Experience = require( 'Module:Experience' )
local Addcommas = require( 'Module:Addcommas' )

local p = {}

local MONSTER_DATA = require( 'Module:Slayer weightings/MonsterData' )
local MONSTER_RENAMES = {
	--TEMP: until the wiki can be rid of this "aviansies" abomination, just do a rename if it's ever encountered
	["Aviansies"] = "Aviansie",
	--TEMP: another hack; apparently "Kalphite" is used in slayer cats but not in MonsterData
	["Kalphite"] = "Kalphites",
	["Fleshcrawlers"] = "Flesh crawlers",
	["Nechryael"] = "Nechryaels",
	["Cres's creations"] = "Cres creations",
	["Rockslugs"] = "Rock slugs",
	["Turoth"] = "Turoths",
	["Infernal mages"] = "Infernal magi",
	["Kurask"] = "Kurasks",
}

local UNLOCK_IDS = {
	["Unlock Aquanites task"] = 1,
	["Unlock Muspah task"] = 2,
	["Unlock Nihils task"] = 3,
	["Unlock Glacor task"] = 4,
	["Unlock Tormented Demon task"] = 5,
	["Unlock Nightmare Creatures task"] = 6,
	["Unlock God Wars Dungeon"] = 7,
	["Unlock Fire Cape/Special technique"] = 8,
	["Completed Karamja Hard Tasks"] = 9,
	["Unlock Prifddinas"] = 10,
	["Unlock Morytania"] = 11,
	["Ancient Cavern"] = 12,
}

local QUEST_IDS = {
	["Ritual of the Mahjarrat"] = 1,
	["Branches of Darkmeyer"] = 2,
	["Children of Mah"] = 3,
	["Dishonour among Thieves"] = 4,
	["Path of Glouphrie"] = 5,
	["Birthright of the Dwarves"] = 6,
	["Regicide"] = 7,
	["One of a Kind"] = 8,
	["The Light Within"] = 9,
	["Fate of the Gods"] = 10,
	["What Lies Below"] = 11,
	["Mogre miniquest"] = 12,
	["Ernest the Chicken"] = 13,
	["Horror from the Deep"] = 14,
	["Legends Quest"] = 15,
	["Royal Trouble"] = 16,
	["Desert Treasure"] = 17,
	["Haunted Mine"] = 18,
	["Cabin Fever"] = 19,
	["Olaf Quest"] = 20,
	["Rum Deal"] = 21,	
	["Death to the Dorgeshuun"] = 22,
	["Lost City"] = 23,
	["Elemental Workshop I"] = 24,
	["Mournings End Part II"] = 25,
	["Dealing with Scabaras"] = 26,
	["Lunar Diplomacy"] = 27,
	["Fairy Tale II"] = 28,
	["Tale of the Muspah"] = 29,	
	["The World Wakes"] = 30,
	["Bringing Home the Bacon"] = 31,
	["Return of Lucien"] = 32,
	["Unwelcome Guests"] = 33,
	["Dragon Slayer"] = 34,
	["Visions of Havenhythe"] = 35
}

local OTHER_IDS = {
	["Free to Play"] = 1,
}


function p.dumpMonstersList()
	local ret = {}
	for m,v in pairs(MONSTER_DATA) do
		table.insert(ret, m)
	end
	table.sort(ret)
	return table.concat(ret, ',')
end


--
-- Creates a "status" table that holds all information needed to check
-- if a player meets task requirements. This function is purely for convenience.
-- You are free to create your own table and pass it to the various functions,
-- but using this to create your table helps to keep it from being malformed.
--
-- The strings in quests, unlocks, other, and blocks arrays should match
-- EXACTLY with strings in the respective IDS table.
--
-- @param stats {table} A table whose keys and values will be used to update
--						the default stats table.
-- @param quests {array} An array containing strings of quests that should be
--						marked as complete.
-- @param unlocks {array} An array containing strings of unlocks that should be
--						marked as complete.
-- @param other {array} An array containing strings of other things that should be
--						marked as complete.
-- @param blocks {array} An array containing strings of tasks that should be
--						treated as blocked.
-- @return {table} See status table documentation below.
--
function p.create_status(stats, quests, unlocks, other, blocks)
	
	--[[
	The status table needs to keep this layout in order to check requirements.
	
	The Stats subtable should hold all levels for the player. You can put any
	key in the Stats subtable, but make sure to have all the keys required for
	your task data.
	
	The Quests subtable consists of names of quests for keys with values 
	true if completed and false if not completed.
	
	The Unlocks subtable consists of names of unlocks for keys with values
	true if unlocked and false if not unlocked. 
	
	The Other subtable consists of the names of other tasks (like barbarian
	training) as keys with values true if completed and false if not.
	
	If any required subtable key has value false, check_requirements will by 
	default return false (equivalent to not being able to get the task). 
	You need to manually change that function to check for unlocks which may 
	actually block a task. For example, Stop the Wyvern is an unlock,
	but unlocking it blocks the task. This logic is handled in check_requirements.
	
	]]
	local status = {
		Stats = {
			Slayer = 1,
			Magic = 1,
			Dungeoneering = 1,
			Agility = 1,
			Defence = 1,
			Strength = 1,
			Hitpoints = 1,
		},
		Quests = {},
		Unlocks = {},
		Other = {},
		Blocks = {}		
	}


	--[[
	Populate required quests, unlocks, and others with false values by default.
	]]
	for quest_name, _ in pairs(QUEST_IDS) do
		p.set_quest_incomplete(status, quest_name, true)
	end

	for unlock_name, _ in pairs(UNLOCK_IDS) do
		p.set_unlock_inactive(status, unlock_name, true)
	end

	for other_name, _ in pairs(OTHER_IDS) do
		p.set_other_incomplete(status, other_name, true)
	end


	--[[
	If you pass in stats, quests, or unlocks, they will be updated here.
	]]
	if stats ~= nil then
		for k, v in pairs(stats) do
			p.set_stat(status, k, v)
		end
	end

	if quests ~= nil then
		p.set_quests_complete(status, quests)
	end

	if unlocks ~= nil then
		p.set_unlocks_active(status, unlocks)
	end

	if other ~= nil then
		p.set_others_complete(status, other)
	end

	if blocks ~= nil then
		p.add_blocks(status, blocks)
	end

	return status
end

function p.set_stat(status, statName, statValue)
	-- There probably doesn't need to be a check here to make sure the
	-- stat being set already exists since extraneous stats should have no effect

	-- Might want to check that statValue is a number though
	status['Stats'][statName] = statValue
end

function p.set_quest_complete(status, questName)
	if status['Quests'][questName] == nil and questName ~= "undefined" then
		error(questName .. ' is not a valid quest name! Check your calculator form!')
	end
	status['Quests'][questName] = true
end

function p.set_quest_incomplete(status, questName, bypassCheck)
	if status['Quests'][questName] == nil and questName ~= "undefined" and not bypassCheck then
		error(questName .. ' is not a valid quest name! Check your calculator form!')
	end
	status['Quests'][questName] = false
end

function p.set_quests_complete(status, questNames)
	if questNames ~= nil then
		for _, questName in pairs(questNames) do
			p.set_quest_complete(status, questName)
		end
	end
end

function p.set_quests_incomplete(status, questNames)
	if questNames ~= nil then
		for _, questName in pairs(questNames) do
			p.set_quest_incomplete(status, questName)
		end
	end
end

function p.set_unlock_active(status, unlockName)
	if status['Unlocks'][unlockName] == nil and unlockName ~= "undefined" then
		error(unlockName .. ' is not a valid unlock name! Check your calculator form!')
	end
	status['Unlocks'][unlockName] = true
end

function p.set_unlock_inactive(status, unlockName, bypassCheck)
	if status['Unlocks'][unlockName] == nil and unlockName ~= "undefined" and not bypassCheck then
		error(unlockName .. ' is not a valid unlock name! Check your calculator form!')
	end
	status['Unlocks'][unlockName] = false
end

function p.set_unlocks_active(status, unlockNames)
	if unlockNames ~= nil then
		for _, unlockName in pairs(unlockNames) do
			p.set_unlock_active(status, unlockName)
		end
	end
end

function p.set_unlocks_inactive(status, unlockNames)
	if unlockNames ~= nil then
		for _, unlockName in pairs(unlockNames) do
			p.set_unlock_inactive(status, unlockName)
		end
	end
end

function p.set_other_complete(status, otherName)
	if status['Other'][otherName] == nil and otherName ~= "undefined" then
		error(otherName .. ' is not a valid other name! Check your calculator form!')
	end
	status['Other'][otherName] = true
end

function p.set_other_incomplete(status, otherName, bypassCheck)
	if status['Other'][otherName] == nil and otherName ~= "undefined" and not bypassCheck then
		error(otherName .. ' is not a valid other name! Check your calculator form!')
	end
	status['Other'][otherName] = false
end

function p.set_others_complete(status, otherNames)
	if otherNames ~= nil then
		for _, otherName in pairs(otherNames) do
			p.set_other_complete(status, otherName)
		end
	end
end

function p.set_others_incomplete(status, otherNames)
	if otherNames ~= nil then
		for _, otherName in pairs(otherNames) do
			p.set_other_incomplete(status, otherName)
		end
	end
end

function p.add_block(status, taskName)
	-- Might want to check for dupes
	-- Might want to check for length, although not having a restriction
	-- here increases flexibility.
	table.insert(status['Blocks'], taskName)
end

function p.remove_block(status, taskName)
	toRemove = {}
	-- Note that because the indices are increasing and being
	-- added to the front of toRemove, the order of elements in
	-- toRemove will be decreasing.
	-- This avoids issues when removing table elements which changes
	-- indices of elements that come later in the table.
	for index=1,#status['Blocks'] do
		if status['Blocks'][index] == taskName then
			table.insert(toRemove, 1, index)
		end
	end
	for i=1,#toRemove do
		table.remove(status['Blocks'], toRemove[i])
	end
end

function p.add_blocks(status, taskNames)
	if taskNames ~= nil then
		for _, taskName in pairs(taskNames) do
			p.add_block(status, taskName)
		end
	end
end

function p.remove_blocks(status, taskNames)
	if taskNames ~= nil then
		for _, taskName in pairs(taskNames) do
			p.remove_block(status, taskName)
		end
	end	
end


function p.check_master(masterName)
	local validMasterNames = {
		["TuraelSpria"] = 1,
		["Jacquelyn"] = 1,
		["Raptor"] = 1,
		["The Raptor"] = 1,
		["Vannaka"] = 1,
		["MazchnaAchtryn"] = 1,
		["Chaeldar"] = 1,
		["Kuradal"] = 1,
		["Mandrith"] = 1,
		["Morvran"] = 1,
		["Laniakea"] = 1,
		["Sumona"] = 1,
		["DuradelLapalok"] = 1,
	}
	
	if masterName and validMasterNames[masterName] then
		return masterName
	end
	
	return nil
end

--
-- Simple mw.loadData wrapper used to access data located on module subpages
--
-- @param item {string} Slayer master to retrieve table for
-- @return {table} Table of master task data
--
function p.get_table(master)

    if not p.check_master(master) then
    	error("Invalid master name: " .. tostring(master));
	end
    	
    local noErr, ret = pcall( mw.loadData, 'Module:Slayer_weightings/' .. master )

    if noErr then
        return ret
    end

    error( ret )
end

function check_quest(quests, questName, taskMonsterName)
	if quests[questName] == nil then
		error(string.format("'%s' is not a valid quest. Check your requirements for monster '%s'", questName, taskMonsterName))	
	end
	
	if quests[questName] == false then
		mw.log("    FAIL: missing quest " .. questName)
		return false
	end
	
	return true
end

--
-- Check to see if a player with the current status has the requirements to get
-- the task with id taskMonsterId. This should stay internal to this module
-- to avoid extra complexity for those using the module.
--
-- @param status {table} The status table corresponding to the player. See
--						create_status() documentation for more details.
-- @param requirements {table} A table containing the requirements for this task.
--							 See below for an example of the expected layout.
-- @param taskMonsterName {string} The name of the assigned monster.
-- @return {boolean} Returns false if any requirement is failed or if the task is
--					blocked. Returns true otherwise.
--
function check_requirements(status, requirements, taskMonsterName)
	quests = status['Quests']
	unlocks = status['Unlocks']
	other = status['Other']
	stats = status['Stats']
	blocks = status['Blocks']
	
	mw.log("Checking requirements for monster: " .. taskMonsterName)
	
--	Example requirements table
--	requirements= {Slayer= 66, Combat= 60, Unlock= "Stop the Wyvern", Quest= "Bone Voyage"}
--	In this implementation, values are always expected to be singular.
--	It may be that a slayer monster in the future requires quests A and B,
--	where A does not require B and B does not require A. Then the data and this
--	module will need to be updated to store Quests as arrays and check each quest.
--	EX:
-- requirements= {Slayer= 66, Combat= 60, Unlock= {"Stop the Wyvern"}, Quest= {"Bone Voyage"}}

	for _, blockName in ipairs(blocks) do
		if taskMonsterName == blockName then
			mw.log("    FAIL: blocked")
            return false
		end
	end

	for k, v in pairs(requirements) do
		if k == 'Quest' then
			if type(v) == "string" then
				-- Quest req is a single quest name
				if not check_quest(quests, v, taskMonsterName) then
					mw.log("    FAIL: missing quest " .. v)
					return false
				end
			elseif type(v) == "table" then
				-- Quest req is a table of quest names; apply AND logic (all must be true)
				for _, questName in ipairs(v) do
					if not check_quest(quests, questName, taskMonsterName) then
						if taskMonsterName == "Dust devils" then
							error("    FAIL: missing quest " .. v)
						end
						mw.log("    FAIL: missing quest " .. v)
						return false
					end
				end
			end
		elseif k == 'Other' then
			if other[v] == nil then
				error(string.format("'%s' is not a valid other. Check your requirements for monster '%s'", v, taskMonsterName))	
			end
			if other[v] == false then
				mw.log("    FAIL: missing other " .. v)
				return false
			end
		elseif k == 'Unlock' then
			if unlocks[v] == nil then
				error(string.format("'%s' is not a valid unlock. Check your requirements for monster '%s'", v, taskMonsterName))	
			end
			if unlocks[v] == false then
				mw.log("    FAIL: missing unlock " .. v)
				return false
			end
		elseif stats[k] ~= nil then
			if v < 0 then
				-- required skill value is negative; apply "less than" logic
				if stats[k] >= -v then
					mw.log("    FAIL: missing stat (less than) " .. k)
					return false
				end
			else
				-- required skill value is positive; apply "greater-or-equal" logic
				if stats[k] < v then
					mw.log("    FAIL: missing stat " .. k)
					return false
				end
			end
		else
			mw.log("    ERROR-FAIL: Unhandled requirement type: " .. k)
			return false
		end
	end

	mw.log("    PASS: reqs met")
	return true
end

function p.get_effective_table(tableToReduce, status, returnDisallowed)
	local available = {}
	local unavailable = {}
	for taskMonsterName, taskValue in pairs(tableToReduce) do
		if taskMonsterName ~= nil and taskMonsterName ~= "" then
			taskMonsterName = MONSTER_RENAMES[taskMonsterName] or taskMonsterName
			if not MONSTER_DATA[taskMonsterName] then
				error("Invalid monster name: " .. taskMonsterName)
			end
			
	        local newTaskValue = {
	            name = taskMonsterName,
	            requirements = MONSTER_DATA[taskMonsterName].requirements,
	            weight = taskValue.weight,
	            image = MONSTER_DATA[taskMonsterName] and MONSTER_DATA[taskMonsterName]['icon'] or nil
	        }
	
			local reqs
			local pass_req

			-- use slayer master-specific reqs if present
			-- else use the default monster-based reqs
			if taskValue.requirements then 
				reqs = taskValue.requirements
			else
				reqs = MONSTER_DATA[taskMonsterName].requirements
			end

			if type(reqs[1]) == "table" then
				-- reqs is a table of a table of reqs, apply OR logic (at least one need be true)
				for _, req in ipairs(reqs) do
					pass_req = check_requirements(status, req, taskMonsterName)
					
					if pass_req then
						break
					end
				end
			else
				-- reqs is a single requirement table
				pass_req = check_requirements(status, reqs, taskMonsterName)
			end
			
			if pass_req then
				available[taskMonsterName] = newTaskValue
			elseif returnDisallowed == true then
				unavailable[taskMonsterName] = newTaskValue
			end
		end
	end
	return available, unavailable
end

function p.get_masters_that_assign(taskName)
	mastersThatAssign = {}
	for _, tableName in ipairs(tableNames) do
		taskTable = p.get_table(tableName)
		for taskMonsterName, _ in pairs(taskTable) do
			if MONSTER_DATA[taskMonsterName] then
				table.insert(mastersThatAssign, tableName)
			end
		end
	end
	return mastersThatAssign
end


return p