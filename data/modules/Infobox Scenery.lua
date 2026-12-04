--------------------------
-- Module for [[Template:Infobox Scenery]]
------------------------
local p = {}

local onmain = require('Module:Mainonly').on_main
local infobox = require('Module:Infobox')
local tb = require('Module:Trailblazer Region')

function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)
	local default_version_index = tonumber(args.defver) or 1

	ret:defineParams{
		{ name = 'name', func = 'name' },
		{ name = 'image', func = 'image' },
		{ name = 'image_bucket', func = { name = image_bucket, params = { 'image' }, flag = 'p' } },
		{ name = 'release', func = 'release' },
		{ name = 'removal', func = 'removal' },
		{ name = 'aka', func = 'has_content' },
		{ name = 'members', func = 'has_content' },
		{ name = 'quest', func = 'has_content' },
		{ name = 'questdisp', func = { name = questdisparg, params = { 'quest' } }, dupes = true },
		{ name = 'location', func = 'has_content' },
		{ name = 'leagueRegion', func = tb.regionsForInfobox },
		{ name = 'leagueRegion_raw', func = { name = 'has_content', params = { 'leagueRegion' }, flag = 'p' } },
		{ name = 'options', func = 'has_content' },
		{ name = 'respawn', func = respawnarg },
		{ name = 'icon', func = 'has_content' },
		{ name = 'examine', func = 'has_content' },
		{ name = 'map', func = maparg },
		{ name = 'shopversion', func = 'has_content' },
		{ name = 'dropversion', func = 'has_content' },

        { name = 'usesinfobox', func = { name = tostring, params = { 'Scenery' }, flag = 'r' } },
		{ name = 'id', func = 'has_content' },
		{ name = 'id_bucket', func = { name = idbucket, params = { 'id' }, flag = 'p' } },
		{ name = 'chisel_link_obj', func = { name = 'chisel_link', params = { 'id', 'name', 'object' }, flag = { 'p', 'p', 'r' } } },
		{ name = 'default_version', func = { name = is_default_version, params = { args['bucketname' .. default_version_index] or '', args['version' .. default_version_index] or '', 'bucketname', 'version' }, flag = { 'r', 'r', 'd', 'd' } } },
	}

	ret:defineLinks({ hide = true })
	
	ret:useBucket('infobox_scenery', {
		image_bucket = 'image',
		release = 'release',
		members = 'is_members_only',
		id_bucket = 'object_id',
		leagueRegion_raw = 'league_region',
		default_version = 'default_version',
		examine = 'examine',
	})

	ret:useBucket('object_id', {
		id_bucket = 'id'
	})

	ret:setMaxButtons(8)
	ret:create()
	ret:cleanParams()

	ret:customButtonPlacement(true)
	ret:addButtonsCaption()
	
	ret:linkParams {
		{ 'quest', 'questdisp' },
	}

	ret:defineName('Infobox Scenery')
	ret:addClass('infobox-scenery')

	ret:addRow{
		{ tag = 'argh', content = 'name', class='infobox-header', colspan = '20' }
	}
	:pad(20)

	ret:addRow{
		{ tag = 'argd', content = 'image', class='infobox-image infobox-full-width-content', colspan = '20' }
	}
	:pad(20)

	ret:addRow{
		{ tag = 'th', content = 'Released', colspan = '8' },
		{ tag = 'argd', content = 'release', colspan = '12' }
	}

	if ret:paramDefined('removal') then
		ret:addRow{
			{ tag = 'th', content = 'Removal', colspan = '8' },
			{ tag = 'argd', content = 'removal', colspan = '12' }
		}
	end

	if ret:paramDefined('aka') then
		ret:addRow{
			{ tag = 'th', content = 'Also called', colspan = '8' },
			{ tag = 'argd', content = 'aka', colspan = '12' }
		}
	end

	ret:addRow{
		{ tag = 'th', content = '[[Members]]', colspan = '8' },
		{ tag = 'argd', content = 'members', colspan = '12' }
	}
	
	if ret.switchfo or not ret:paramGrep('quest', 'no') then
		ret:addRow{
			{ tag = 'th', content = '[[Quest]]', colspan = '8' },
			{ tag = 'argd', content = 'quest', colspan = '12' }
		}
	end
	
	if ret:paramDefined('location', 'all') then
		ret:addRow{
			{ tag = 'th', content = '[[Locations|Location]]', colspan = '8' },
			{ tag = 'argd', content = 'location', colspan = '12' }
		}
	end
	
	if ret:paramDefined('leagueRegion', 'all') then
		ret:addRow{
			{ tag = 'th', content = '[[Demonic Pacts League|League]] region', colspan = '8' },
			{ tag = 'argd', content = 'leagueRegion', colspan = '12' },
			meta = {addClass = 'leagues-global-flag'}
		}
	end
	
	if ret:paramDefined('respawn') then
		ret:addRow{
			{ tag = 'th', content = 'Respawn time', colspan = '8' },
			{ tag = 'argd', content = 'respawn', colspan = '12' }
		}
	end
	
	if ret:paramDefined('icon', 'all') then
		ret:addRow{
			{ tag = 'th', content = '[[Map icon]]', colspan = '8' },
			{ tag = 'argd', content = 'icon', colspan = '12' }
		}
	end

	if ret:paramDefined('options') then
		ret:addRow{
			{ tag = 'th', content = '[[Choose Option|Options]]', colspan = '8' },
			{ tag = 'argd', content = 'options', colspan = '12' }
		}
	end

	ret:addRow{
		{ tag = 'th', content = '[[Examine]]', colspan = '8' },
		{ tag = 'argd', content = 'examine', colspan = '12' }
	}
	:pad(20)

	local map_defined = ret:paramGrep('map', function(x) return (x or 'N/A') ~= 'N/A' end)
	if map_defined then
		ret:addRow{
			{ tag = 'th', content = 'Map', class = 'infobox-subheader', colspan = '20' }
		}
		:addRow{
			{ tag = 'argd', content = 'map', colspan = '20', class = 'infobox-full-width-content infobox-image' }
		}
	end

	ret:addRow{
		{ tag = 'th', content = 'Advanced data', class = 'infobox-subheader', colspan = '20' },
		meta = {addClass = 'advanced-data'}
	}
	:pad(20, 'advanced-data')
	:addRow{
		{ tag = 'th', content = 'Object ID', colspan = '8' },
		{ tag = 'argd', content = 'id',  colspan = '12' },
		meta = {addClass = 'advanced-data'}
	}
	:addRow{
		{ tag = 'th', content = 'Link', colspan = '8' },
		{ tag = 'argd', content = 'chisel_link_obj',  colspan = '12' },
		meta = {addClass = 'advanced-data'}
	}
	:pad(20, 'advanced-data')

	ret:addVersionBasedVars('ShopInfo_members', 'shopversion', 'members')
	ret:addVersionBasedVars('ShopInfo_location', 'shopversion', 'location')
	ret:addVersionBasedVars('ShopInfo_LeagueRegion', 'shopversion', 'leagueRegion_raw')
	ret:addVersionBasedVars('LeagueRegion', 'dropversion', 'leagueRegion_raw')

	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		ret:wikitext(addcategories(a1, a2))
	end
	return ret:tostring()
end

function respawnarg(arg)
	if not infobox.isDefined(arg) then
		return nil
	end

	-- if arg is a valid number, display ticks and seconds
	if tonumber(arg) then
		local plural = tonumber(arg) ~= 1 and 's' or ''
		return arg .. ' tick' .. plural .. ' (' .. arg * 0.6 .. ' seconds)'
	end

	-- if arg isn't a number, return it unmodified
	return arg
end

function maparg(arg)
	if not infobox.isDefined(arg) then
		return nil
	end

	if string.lower(arg) == 'no' then
		return 'N/A'
	end

	return arg
end

function image_bucket(arg)
	local _img = {}
	for i in string.gmatch(arg, "[Ff]ile:.-%.png") do
		table.insert(_img, i)
	end
	for i in string.gmatch(arg, "[Ff]ile:.-%.gif") do
		table.insert(_img, i)
	end
	if #_img == 0 then
		return nil
	end
	return table.concat(_img, '&&SPLITPOINT&&')
end

-- Filter non-numerical IDs and separate with splitpoint for use in bucket
-- Example: '123 ,hist234, 456' => '123&&SPLITPOINT&&456'
function idbucket(id)
	if not infobox.isDefined(id) then
		return nil
	end
	local res = {}
	for id_i in string.gmatch(id, "[^,]+") do
		local trimmed = id_i:gsub("^%s*(.-)%s*$", "%1")
		if tonumber(trimmed) then
			table.insert(res, trimmed)
		end
	end
	return table.concat(res, '&&SPLITPOINT&&')
end

function is_default_version(default_bucketVer, default_textVer, bucketVer, textVer)
	if default_bucketVer ~= '' then
		local tmp = default_bucketVer == bucketVer
		return tmp
	end
	if default_textVer ~= '' then
		local tmp = default_textVer == textVer
		return tmp
	end
	return true --If we don't have any versions then we are the default version
end

function addcategories(args, catargs)
	local ret = { 'Scenery' }

 	-- Add the associated category if the parameter has content
	local defined_args = {
		aka = 'Pages with AKA',
	}
	for n, v in pairs(defined_args) do
		if catargs[n] and catargs[n].one_defined then
			table.insert(ret, v)
		end
	end

 	-- Add the associated category if the parameter doesn't have content
 	local notdefined_args = {
 		image = 'Needs image',
 		map = 'Needs map',
 		members = 'Needs members status',
 		release = 'Needs release date',
 		examine = 'Needs examine added',
 		options = 'Needs options',
 		id = 'Needs ID'
 	}
	for n, v in pairs(notdefined_args) do
		if catargs[n] and catargs[n].all_defined == false then
			table.insert(ret, v)
		end
	end
	
	if args['options'] and catargs['options'].one_defined then
		if string.lower(args['options'].d or '') == 'none' then
			table.insert(ret, 'Non-interactive scenery')
		else
			table.insert(ret, 'Interactive scenery')
		end
	end
	
    -- release year
    local year = args.release.d:match('%d%d%d%d')
    if year then
        table.insert(ret, 'Content released in '..year)
    end
    if args.release.switches then
        for _, v in ipairs(args.release.switches) do
            year = v:match('%d%d%d%d')
            if year then
                table.insert(ret, 'Content released in '..year)
            end
        end
    end
	
	local cat_map = {
		-- Parameters that have text
		-- map a category to a value
		matches = {
			members = { yes = 'Members\' scenery', no = 'Free-to-play scenery' },
		}
	}
	
	-- searches
	for n, v in pairs(cat_map.matches) do
		for m, w in pairs(v) do
			if args[n] then
				if string.lower(tostring(args[n].d) or '') == m then
					table.insert(ret, w)
				end
				if args[n].switches then
					for _, x in ipairs(args[n].switches) do
						if string.lower(tostring(x)) == m then
							table.insert(ret, w)
						end
					end
				end
			end
		end
	end

	-- combine table and format category wikicode
	for i, v in ipairs(ret) do
		if (v ~= '') then
			ret[i] = string.format('[[Category:%s]]', v)
		end
	end

	return table.concat(ret, '')
end

function questdisparg(quest)
	if quest == nil or string.lower(quest) == 'no' then
		return 'infobox-cell-hidden'
	else
		return 'infobox-cell-shown'
	end
end

return p