--------------------------
-- Module for [[Template:Infobox Reward]]
------------------------
local p = {}

local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local infobox = require('Module:Infobox')
local commas = require('Module:Addcommas')._add
local currency_image = require('Module:Currency Image')
local cleanimg = require('Module:Clean image').clean

local isDefined = infobox.isDefined

-- Main function called with invokes
function p.main(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
		{ name = 'image', func = imgarg },
        { name = 'name', func = 'name' },
        { name = 'release', func = 'release' },
        { name = 'removal', func = 'removal' },
        { name = 'members', func = yes_no_param },
        { name = 'description', func = 'has_content' },
        { name = 'tooltip', func = 'has_content' },
        { name = 'requirements', func = 'has_content' },
        { name = 'repeatable', func = yes_no_param },
		{ name = 'id', func = 'hasContent' },
        { name = 'id_bucket', func = { name = idbucket, params = { 'id' }, flag = 'p' } },
		{ name = 'structlink', func = { name = structlink, params = { 'id' } } },
    }

	ret:useBucket('struct_id', {
		id_bucket = 'id'
	})

    ret:create()
    ret:cleanParams()

	ret:defineLinks()

    ret:defineName('Infobox Reward')
    ret:addButtonsCaption()

    -- PARAMETER: name
    ret:addRow {
        { tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' }
    }
    ret:pad(20)

    -- PARAMETER: image
    ret:addRow {
        { tag = 'argd', content = 'image', class = 'infobox-image infobox-full-width-content', colspan = '20' }
    }
    ret:pad(20)

    -- PARAMETER: release
    ret:addRow {
        { tag = 'th', content = 'Release', colspan = '8' },
        { tag = 'argd', content = 'release', colspan = '12' }
    }

    -- PARAMETER: removal
    if ret:paramDefined('removal') then
        ret:addRow {
            { tag = 'th', content = 'Removal', colspan = '8' },
            { tag = 'argd', content = 'removal', colspan = '12' }
        }
    end

    -- PARAMETER: members
    ret:addRow {
        { tag = 'th', content = '[[Members]]', colspan = '8' },
        { tag = 'argd', content = 'members', colspan = '12' }
    }

    -- PARAMETER: description
    if ret:paramDefined('description') then
        ret:addRow {
            { tag = 'th', content = 'Description', colspan = '8' },
            { tag = 'argd', content = 'description', colspan = '12' }
        }
    end

    -- PARAMETER: tooltip
    if ret:paramDefined('tooltip') then
        ret:addRow {
            { tag = 'th', content = 'Tooltip', colspan = '8' },
            { tag = 'argd', content = 'tooltip', colspan = '12' }
        }
    end

    -- PARAMETER: requirements
    if ret:paramDefined('requirements') then
        ret:addRow {
            { tag = 'th', content = 'Requirements', colspan = '8' },
            { tag = 'argd', content = 'requirements', colspan = '12' }
        }
    end

    -- PARAMETER: repeatable
    if ret:paramDefined('repeatable') then
        ret:addRow {
            { tag = 'th', content = 'Repeatable', colspan = '8' },
            { tag = 'argd', content = 'repeatable', colspan = '12' }
        }
    end
	
	ret:pad(20, 'advanced-data')
	:addRow{
		{ tag = 'th', content = 'Advanced data', class = 'infobox-subheader', colspan = '20' },
		meta = {addClass = 'advanced-data'}
	}
	:pad(20, 'advanced-data')
	
	ret:addRow{
		{ tag = 'th', content = 'ID', colspan = '8' },
		{ tag = 'argd', content = 'id', colspan = '12' },
		meta = {addClass = 'advanced-data'}
	}
	
	local id_is_num = ret:paramGrep('id', function(x) return (tonumber(x) or 'false') ~= 'false' end)
	
	if id_is_num then
		ret:addRow{
			{ tag = 'th', content = 'Links', colspan = '8' },
			{ tag = 'argd', content = 'structlink', colspan = '12' },
			meta = {addClass = 'advanced-data'} 
		}
	end
	ret:pad(20)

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

function yes_no_param(args)
    if not isDefined(args) then
        return nil
    end

    if yesno(args) then
        return 'Yes'
    else
        return 'No'
    end
end

function link_only(name, txt)
    if not isDefined(name) then
        return nil
    elseif not isDefined(txt) then
        return '[[' .. name .. ']]'
    else
        return '[[' .. name .. '|' .. txt .. ']]'
    end
end

function idbucket(id)
    if infobox.isDefined(id) and id:lower() ~= 'no' and id:lower() ~= 'none' then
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

function addcategories(args, catargs)
    local ret = { 'Rewards' }

    local cat_map = {
        -- Added if the parameter has content
        defined = {
			
        },
        -- Added if the parameter has no content
        notdefined = {
            image = 'Rewards missing image',
            members = 'Rewards missing members',
            release = 'Rewards missing release'
        },
    }
	
	-- ids
	if not catargs.id.all_defined then
		table.insert(ret, 'Rewards missing ID')
	end

    -- Run and add mapped categories
    for n, v in pairs(cat_map.defined) do
        if catargs[n] and catargs[n].one_defined then
            table.insert(ret, v)
        end
    end
    for n, v in pairs(cat_map.notdefined) do
        if catargs[n] and catargs[n].all_defined == false then
            table.insert(ret, v)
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

return p