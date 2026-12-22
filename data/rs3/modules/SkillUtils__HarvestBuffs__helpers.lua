--[[

Template helpers

]]--
local buffs = require('Module:SkillUtils/HarvestBuffs')
local arr = require('Module:Array')

local p = {}

function p.extract_matches(tbl, matcher)
	local ret = {}
	for key, value in pairs(tbl) do
		if value[matcher] then
			ret[key] = value
		end
	end
	return ret
end

function p.template_util()
	local group_table = {}
	table.insert(group_table, "param = buffs|Harvest buffs||group|{{#switch:{{{patch_type|}}}")
	for key, _ in pairs(buffs.base) do
		if key ~= "boost" then
			local match_list = p.extract_matches(buffs, key)
			local match_names = "| " .. key .. "="
			local to_add = ''
			for m, __ in pairs(match_list) do
				if m:match("aura1") then
					to_add = "aura"
					match_names = match_names .. to_add .. ","
				elseif m:match("outfit_m") then
					to_add = "outfit"
					match_names = match_names .. to_add .. ","
				elseif m:match("flower_harvester1") then
					to_add = "flower_harvester"
					match_names = match_names .. to_add .. ","
				elseif m:match("ent") then 
					to_add = "familiar"
					match_names = match_names .. to_add .. ","
				elseif not m:match("aura") and not m:match("outfit") and not m:match("flower_harvester") and not m:match("wolpertinger") then
					to_add = tostring(m)
					match_names = match_names .. to_add .. ","
				end
			end
			table.insert(group_table, match_names:sub(1,-2))
		end
	end
	table.insert(group_table, "| #default = None")
	table.insert(group_table, "}}")
	for _, val in ipairs(group_table) do
		mw.log(val)
	end
	
	local type_table = {}
	for key, _ in pairs(buffs.base) do
		if key ~= "boost" then
			type_table[key] = {}
			local match_list = p.extract_matches(buffs, key)
			for m, __ in pairs(match_list) do
				if m:match("aura1") then
					to_add = "aura"
					table.insert(type_table[key], to_add)
				elseif m:match("outfit_m") then
					to_add = "outfit"
					table.insert(type_table[key], to_add)
				elseif m:match("flower_harvester1") then
					to_add = "flower_harvester"
					table.insert(type_table[key], to_add)
				elseif not m:match("aura") and not m:match("outfit") and not m:match("flower_harvester") then
					to_add = tostring(m)
					table.insert(type_table[key], to_add)
				end
			end
		end
	end
	
	local buff_table = {}
	for key, val in pairs(buffs) do
		if key ~= "base" then
			if key:match("aura1") then
				buff_table["aura"] = {"param = aura|Greenfingers aura|None|","buttonselect","|None,Basic,Greater,Master,Supreme,Legendary"}
			elseif key:match("outfit_m") then
				buff_table["outfit"] = {"param = outfit|Farmer outfit|None|","buttonselect","|None,Tree farmer outfit,Master farmer outfit"}
			elseif key:match("flower_harvester1") then
				buff_table["flower_harvester"] = {"param = flower_harvester|Flower harvester tier|None|","buttonselect","|None,Competent (102),Expert (106),Master (110),Grandmaster (114)"}
			elseif not key:match("aura") and not key:match("outfit") and not key:match("flower_harvester") then
				buff_table[key] = {"param = " .. key .. "|" .. val["name"] .. "||", "toggleswitch", ""}
			end
		end
	end
	
	for key, val in pairs(buff_table) do
		local switchstring = "{{#switch:{{{patch_type|}}}|"
		for k, v in pairs(type_table) do
			if arr.contains(v, key) then
				switchstring = switchstring .. k .. "|"
			end
		end
		switchstring = switchstring:sub(1,-2) .. "=" .. val[2] .. " |hidden}}"
		mw.log(val[1] .. switchstring .. val[3])
	end
end

return p