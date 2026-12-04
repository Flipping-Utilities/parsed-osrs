--------------------------
-- Module for [[Template:Infobox Buff]]
------------------------
local p = {}

local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local infobox = require('Module:Infobox')
local cleanimg = require('Module:Clean image').clean
local imgarg, yesnoParam, displayedon, buffordebuff, cat, priority, idbucket, structlink, bucketarg
local addcategories, lookuparg, lookupmultiarg, addcategories_switch_and_d

local displayedon_map = {
	['self'] = { name = 'Self', cat = 'Status effects that are displayed on the player\'s bar'},
	['target'] = { name = 'Target', cat = 'Status effects that are displayed on a target\'s bar'},
	['boss'] = { name = 'Boss', cat = 'Status effects that are displayed on a boss\' bar'},
}

local buffordebuff_map = {
	['buff'] = { name = 'Buff', cat = 'Buffs'},
	['debuff'] = { name = 'Debuff', cat = 'Debuffs'},
	['unspecified'] = { name = 'Unspecified'}
}

local category_map = {
	['uncategorised'] = { name = 'Uncategorised', cat = 'Uncategorised status effects' },
	['offensive abilities'] = { name = 'Offensive abilities', cat = 'Offensive ability status effects' },
	['defensive abilities'] = { name = 'Defensive abilities', cat = 'Defensive ability status effects' },
	['item effects'] = { name = 'Item effects', cat = 'Item status effects' },
	['pet effects'] = { name = 'Pet effects', cat = 'Pet status effects' },
	['auras'] = { name = 'Auras', cat = 'Aura status effects' },
	['status effects'] = { name = 'Status effects', cat = 'General status effects' },
	['skilling'] = { name = 'Skilling', cat = 'Skilling status effects' },
	['invention perks'] = { name = 'Invention perks', cat = 'Invention perk status effects' },
	['boosts'] = { name = 'Gameplay Boosts', cat = 'Gameplay Boost status effects' },
	['gameplay boosts'] = { name = 'Gameplay Boosts', cat = 'Gameplay Boost status effects' },
	['prayers'] = { name = 'Prayers', cat = 'Prayer status effects' },
	['overhead prayers'] = { name = 'Overhead prayers', cat = 'Overhead prayer status effects' },
	['boss specific'] = { name = 'Boss specific', cat = 'Boss specific status effects' },
	['potions'] = { name = 'Potions', cat = 'Potion status effects' },
	['stat buffs'] = { name = 'Stat Buffs', cat = 'Stat Buff status effects' },
	['stat debuffs'] = { name = 'Stat Debuffs', cat = 'Stat Debuff status effects' },
}

local timer_map = {
	['yes'] = { name = 'Yes', cat = 'Status effects that use a timer'}
}

local stacks_map = {
	['yes'] = { name = 'Yes', cat = 'Status effects that use stacks'}
}

local cache_map = {
	['yes'] = { name = 'Yes', cat = 'Status effect pages using information from cache'}
}

local dotd_map = {
	['yes'] = { name = 'Yes', cat = 'Dimension of the Damned status effects'}
}

local leagues_map = {
	['yes'] = { name = 'Yes', cat = 'Leagues status effects'}
}

local beta_map = {
	['yes'] = { name = 'Yes', cat = 'Beta status effects'}
}

local fsw_map = {
	['yes'] = { name = 'Yes', cat = 'Fresh Start Worlds status effects'}
}

-- Main function called with invokes
function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)

	ret:defineParams{
		{ name = 'name', func = 'name' },
		{ name = 'image', func = imgarg },
		{ name = 'vanchor', func = { name = 'has_content', params = { 'version' }, flag = 'p' } },
		{ name = 'release', func = 'release' },
		{ name = 'removal', func = 'removal' },
		{ name = 'members', func = yesnoParam },
		{ name = 'displayedon', func = displayedon },
		{ name = 'desc', func = 'hasContent' },
		{ name = 'buffordebuff', func = buffordebuff },
		{ name = 'cat', func = cat },
		{ name = 'priority', func = priority },
		{ name = 'timer', func = yesnoParam },
		{ name = 'stacks', func = yesnoParam },
		{ name = 'id', func = 'hasContent' },
		{ name = 'histid', func = 'hasContent' },
		{ name = 'id_bucket', func = { name = idbucket, params = { 'id' }, flag = 'p' } },
		{ name = 'histid_bucket', func = { name = idbucket, params = { 'histid' }, flag = 'p' } },
		{ name = 'structlink', func = { name = structlink, params = { 'id' } } },
		{ name = 'cache', func = yesnoParam },
		{ name = 'dotd', func = yesnoParam },
		{ name = 'leagues', func = yesnoParam },
		{ name = 'beta', func = yesnoParam },
		{ name = 'fsw', func = yesnoParam },
		{ name = 'configname', func = { name = configNameDisp, params = { 'configname' } } },
		{ name = 'configname_raw', func = { name = 'name', params = { 'configname' }, flag = 'p' } },
		{ name = 'bucketarg', func = { name = bucketarg, params = {
				'name', 'version', 'image', 'removal', 'displayedon', 'desc', 'buffordebuff', 'cat', 'priority', 'cache', 'dotd', 'leagues', 'beta', 'fsw'
			}, flag = 'd' } }
	}
	
	ret:useBucket('infobox_buff', {
		bucketarg = 'json',
		id_bucket = 'id',
		histid_bucket = 'historical_id',
		configname_raw = 'configname',
	})
	ret:useBucket('struct_id', {
		id_bucket = 'id',
	})

	ret:setMaxButtons(4)
	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement(true)

	ret:defineLinks()

	ret:defineName('Infobox Buff')
	ret:addClass('rsw-infobox plainlinks infobox-buff')

	ret:addButtonsCaption()

	ret:addRow{
		{ tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' }
	}
	:pad(20)

	ret:addRow{
		{ tag = 'argd', content = 'image', class = 'infobox-image infobox-full-width-content', colspan = '20' }
	}
	:pad(20)

	ret:addRow{
		{ tag = 'th', content = 'Release', colspan = '8' },
		{ tag = 'argd', content = 'release', colspan = '12' }
	}

	if ret:paramDefined('removal') then
		ret:addRow{
			{ tag = 'th', content = 'Removal', colspan = '8' },
			{ tag = 'argd', content = 'removal', colspan = '12' }
		}
	end

	ret:addRow{
		{ tag = 'th', content = '[[Members]]', colspan = '8' },
		{ tag = 'argd', content = 'members', colspan = '12' }
	}

	ret:addRow{
		{ tag = 'th', content = 'Displayed on', colspan = '8' },
		{ tag = 'argd', content = 'displayedon', colspan = '12' }
	}

	ret:addRow{
		{ tag = 'th', content = 'Description', colspan = '8' },
		{ tag = 'argd', content = 'desc', colspan = '12' }
	}

	ret:addRow{
		{ tag = 'th', content = 'Buff or debuff', colspan = '8' },
		{ tag = 'argd', content = 'buffordebuff', colspan = '12' }
	}

	ret:addRow{
		{ tag = 'th', content = '[[Buffs and debuffs#Category|Category]]', colspan = '8' },
		{ tag = 'argd', content = 'cat', colspan = '12' }
	}

	ret:addRow{
		{ tag = 'th', content = '[[Buffs and debuffs#Priority|Priority]]', colspan = '8' },
		{ tag = 'argd', content = 'priority', colspan = '12' }
	}

	ret:addRow{
		{ tag = 'th', content = 'Uses timer', colspan = '8' },
		{ tag = 'argd', content = 'timer', colspan = '12' }
	}

	ret:addRow{
		{ tag = 'th', content = 'Uses stacks', colspan = '8' },
		{ tag = 'argd', content = 'stacks', colspan = '12' }
	}

	ret:pad(20, 'advanced-data')
	:addRow{
		{ tag = 'th', content = 'Advanced data', class = 'infobox-subheader', colspan = '20' },
		meta = {addClass = 'advanced-data'}
	}
	:pad(20, 'advanced-data')
	
	ret:addRow {
		{ tag = 'th', content = 'Config name', colspan = '8' },
		{ tag = 'argd', content = 'configname', colspan = '12' },
		meta = { addClass = 'advanced-data' },
	}

	ret:addRow{
		{ tag = 'th', content = 'ID', colspan = '8' },
		{ tag = 'argd', content = 'id', colspan = '12' },
		meta = {addClass = 'advanced-data'}
	}

	local is_historical = ret:paramDefined('histid')
	if is_historical then
		ret:addRow{
			{ tag = 'th', content = 'Historical ID', colspan = '8' },
			{ tag = 'argd', content = 'histid', colspan = '12' }
		}
	end

	local id_is_num = ret:paramGrep('id', function(x) return (tonumber(x) or 'false') ~= 'false' end)

	if id_is_num then
		ret:addRow{
			{ tag = 'th', content = 'Links', colspan = '8' },
			{ tag = 'argd', content = 'structlink', colspan = '12' },
			meta = {addClass = 'advanced-data'}
		}
	end
	ret:pad(20)

	ret:finish()
	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		ret:wikitext(addcategories(a1, a2))
	end

	return ret:tostring()
end

function imgarg(arg)
	if infobox.isDefined(arg) then
		return cleanimg{ file = arg }
	end
	return nil
end

function yesnoParam(param)
	if infobox.isDefined(param) then
		local b = yesno(param)
		if b then
			return 'Yes'
		elseif not b then
			return 'No'
		else
			return nil
		end
	end
	return nil
end

function displayedon(displayed)
	if infobox.isDefined(displayed) then
		if displayed:lower() == 'self' then
			return 'Self'
		elseif displayed:lower() == 'target' then
			return 'Target'
		elseif displayed:lower() == 'boss' then
			return 'Boss'
		end
	end
	return nil
end

function buffordebuff(buff)
	if infobox.isDefined(buff) then
		if buff:lower() == 'buff' then
			return 'Buff'
		elseif buff:lower() == 'debuff' then
			return 'Debuff'
		elseif buff:lower() == 'unspecified' then
			return 'Unspecified'
		end
	end
	return nil
end

function cat(category)
	if infobox.isDefined(category) then
		return lookuparg(category_map, category, 'name')
	end
	return nil
end

function priority(pri)
	if infobox.isDefined(pri) then
		if pri:lower() == 'unspecified' then
			return 'Unspecified'
		else
			local num = string.gsub(pri or '',',','')
			return tonumber(num)
		end
	end
	return nil
end

function idbucket(id)
	if infobox.isDefined(id) and id:lower() ~= "none" then
		local r = string.gsub(id, ', *', infobox.splitpoint)
		return r
	end
	return nil
end

function structlink(id)
	if tonumber(id) ~= nil then
		return string.format('[https://chisel.weirdgloop.org/structs_rs3/index.html?type=structs&id=%s Structs]',id)
	end
	return nil
end

function configNameDisp(name)
	if not infobox.isDefined(name) then
		return nil
	end
	
	return string.gsub(name, "_", "_<wbr>")
end

function lookuparg(t, c, y)
	local arg = t[string.lower(c or '')]
	if arg then
		if y ~= nil and y ~= '' then
			return arg[y]
		else
			return arg
		end
	end
	return nil
end

function lookupmultiarg(t, c, y)
	local out = {}
	if not infobox.isDefined(c) then
		return nil
	end
	c = string.lower(c)
	for i in mw.text.gsplit(c, ',') do
		local arg = t[mw.text.trim(i)]
		if arg then
			table.insert(out, arg[y])
		end
	end
	if #out == 0 then
		return nil
	end
	return out
end

function lookuparg(t, c, y)
	local arg = t[string.lower(c or '')]
	if arg then
		if y ~= nil and y ~= '' then
			return arg[y]
		else
			return arg
		end
	end
	return nil
end

function addcategories_switch_and_d(arg,map,prop,tbl)
	if arg then
		if arg.switches then
			for _, v in ipairs(arg.switches) do
				local cats = lookupmultiarg(map, v, prop)
				if cats then
					for _, catval in pairs(cats) do
						table.insert(tbl, catval)
					end
				end
			end
		end
		if arg.d then
			local cats = lookupmultiarg(map, arg.d, prop)
			if cats then
				for _, v in pairs(cats) do
					table.insert(tbl,v)
				end
			end
		end
	end
end

function addcategories(args, catargs)

	local ret = { 'Status effects' }
		local cat_map = {
		-- Added if the parameter has content
		defined = {
			removal = 'Removed status effects',
			histid = "Status effects with historical IDs"
		},
		-- Added if the parameter has no content
		notdefined = {
			image = 'Needs image',
			members = 'Needs members status',
			release = 'Needs release date',
			configname = 'Needs status effect config name',
		},
	}

	-- ids
	if not (catargs.id.all_defined or catargs.histid.all_defined) then
		table.insert(ret, 'Status effects without ID')
	end

	-- Run and add mapped categories
	for n, v in pairs(cat_map.defined) do
		if catargs[n] and catargs[n].one_defined then
			table.insert(ret,v)
		end
	end
	for n, v in pairs(cat_map.notdefined) do
		if catargs[n] and catargs[n].all_defined == false then
			table.insert(ret,v)
		end
	end

	-- Add the associated displayedon category if matched
	addcategories_switch_and_d(args.displayedon,displayedon_map,'cat',ret)

	-- Add the associated buffordebuff category if matched
	addcategories_switch_and_d(args.buffordebuff,buffordebuff_map,'cat',ret)

	-- Add the associated category category if matched
	addcategories_switch_and_d(args.cat,category_map,'cat',ret)

	-- Add the associated timer category if matched
	addcategories_switch_and_d(args.timer,timer_map,'cat',ret)

	-- Add the associated stacks category if matched
	addcategories_switch_and_d(args.stacks,stacks_map,'cat',ret)

	-- Add the associated cache category if matched
	addcategories_switch_and_d(args.cache,cache_map,'cat',ret)

	-- Add the associated dotd category if matched
	addcategories_switch_and_d(args.dotd,dotd_map,'cat',ret)

	-- Add the associated leagues category if matched
	addcategories_switch_and_d(args.leagues,leagues_map,'cat',ret)
	
	-- Add the associated beta category if matched
	addcategories_switch_and_d(args.beta,beta_map,'cat',ret)

	-- Add the associated Fresh Start Worlds category if matched
	addcategories_switch_and_d(args.fsw,fsw_map,'cat',ret)

	-- combine table and format category wikicode
	for i, v in ipairs(ret) do
		if (v ~= '') then
			ret[i] = string.format('[[Category:%s]]', v)
		end
	end

	return table.concat(ret, '')
end

-- bucket JSON
function bucketarg(name, version, image, removal, displayed, desc, buff, category, pri, cache, dotd, leagues, beta)
	local toJSON = {
		name = name,
		version = version,
		image = image,
		removal = removal,
		displayedon = displayed,
		desc = desc,
		buffordebuff = buff,
		cat = category,
		priority = pri,
		cache = cache,
		dotd = dotd,
		leagues = leagues,
		beta = beta,
		fsw = fsw
	}

	for k,v in pairs(toJSON) do
		if v == '' or (type(v) == 'string' and string.find(v,'action=edit')) then
			toJSON[k] = nil
		end
	end
	return mw.text.jsonEncode(toJSON)
end

return p