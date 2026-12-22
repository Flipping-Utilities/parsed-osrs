-- <nowiki>
local p = {}

local data = mw.loadData('Module:Infobox Research/data')

local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local cleanimg = require('Module:Clean image').clean
local infobox = require('Module:Infobox')
local commas = require('Module:Addcommas')

function p.main(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
        { name = 'name', func = 'name' },
        { name = 'digsite', func = { name = digsitearg, params = { 'digsite' }, flag = 'd' } },
        { name = 'digsitedisp', func = { name = digsitedisp, params = { 'digsite' }, flag = 'd' } },
        { name = 'digsitebucket', func = { name = digsitebucket, params = { 'digsite' }, flag = 'd' } },
        { name = 'image', func = { name = imgarg, params = { 'image', 'digsite' }, flag = { 'd' } } },
        { name = 'imagebackground', func = { name = imgback, params = { 'imagebackground' }, flag = { 'd' } }, dupes = true },
        { name = 'release', func = 'release' },
        { name = 'removal', func = 'removal' },
        { name = 'fieldstudy', func = { name = fieldstudyarg, params = { 'fieldstudy', 'introduction' }, flag = { 'd' } } },
        { name = 'report', func = { name = reportarg, params = { 'report', 'finding' }, flag = { 'd' } } },
        { name = 'type', func = { name = typearg, params = { 'type' }, flag = 'd' }, dupes = true },
        { name = 'typedisp', func = { name = typedisp, params = { 'type' }, flag = 'd' } },
        { name = 'sequence', func = { name = 'numbers', params = { 'sequence' }, flag = { 'd' } } },
        { name = 'id', func = { name = iddisp, params = { 'id' }, flag = 'p' } },
        { name = 'dbrowid', func = { name = iddisp, params = { 'dbrowid' }, flag = 'p' } },
        { name = 'dbrowidbucket', func = { name = idbucket, params = { 'dbrowid' }, flag = 'p' } },
        { name = 'structlink', func = { name = structlink, params = { 'dbrowid' } } },
    }
    
    ret:useBucket('infobox_research', {
        name = 'name',
        digsitebucket = 'dig_site',
    })
    
    ret:useBucket('dbrow', {
    	name = 'name',
    	dbrowidbucket = 'id'
    })

    ret:setMaxButtons(4)
    ret:create()
    ret:cleanParams()
    ret:customButtonPlacement(true)

    ret:defineLinks()

    ret:defineName('Infobox Research')
    ret:addClass('infobox-research')

    ret:addButtonsCaption()

    -- PARAMETER: name
    ret:addRow {
        { tag = 'argh', content = 'name', class = 'infobox-header', colspan = '20' }
    }

    -- PARAMETER: image
    ret:addRow {
        { tag = 'argd', content = 'image', class = 'infobox-image infobox-full-width-content', colspan = '20' },
        meta = { addClass = ret:param('imagebackground', 'r') }
    }
    ret:pad(20)

    -- PARAMETER: release
    -- (update included automatically by infobox)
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

    -- PARAMETER: type
    ret:addRow {
        { tag = 'th', content = 'Type', colspan = '8' },
        { tag = 'argd', content = 'typedisp', colspan = '12' }
    }

    -- PARAMETER: digsite
    ret:addRow {
        { tag = 'th', content = 'Dig site', colspan = '8' },
        { tag = 'argd', content = 'digsitedisp', colspan = '12' }
    }

    -- PARAMETER: fieldstudy
    ret:addRow {
        { tag = 'th', content = 'Field Study', colspan = '8' },
        { tag = 'argd', content = 'fieldstudy', colspan = '12' }
    }

    -- PARAMETER: report
    ret:addRow {
        { tag = 'th', content = 'Report', colspan = '8' },
        { tag = 'argd', content = 'report', colspan = '12' }
    }

    ret:pad(20)

    -- Advanced data
    ret:addRow {
        { tag = 'th', content = 'Advanced data', class = 'infobox-subheader', colspan = '20' },
        meta = { addClass = 'advanced-data' }
    }
    ret:pad(20, 'advanced-data')
    local has_id = ret:paramGrep('id', function(x) return string.lower(x or 'none') ~= 'none' end)
    if has_id then
        ret:addRow {
            { tag = 'th', content = 'ID', colspan = '8' },
            { tag = 'argd', content = 'id', colspan = '12' },
            meta = { addClass = 'advanced-data' }
        }
    end
    local has_dbrowid = ret:paramDefined('dbrowid', 'all')
    if has_dbrowid then
        ret:addRow {
            { tag = 'th', content = 'Dbrow ID', colspan = '8' },
            { tag = 'argd', content = 'dbrowid', colspan = '12' },
            meta = { addClass = 'advanced-data' }
        }
    end

    local id_is_num = ret:paramGrep('dbrowid', function(x) return (tonumber(x) or 'false') ~= 'false' end)
    if id_is_num then
        ret:addRow {
            { tag = 'th', content = 'Links', colspan = '8' },
            { tag = 'argd', content = 'structlink', colspan = '12' },
            meta = { addClass = 'advanced-data' }
        }
    end
    ret:pad(20, 'advanced-data')

    ret:finish()
    if onmain() then
        local a1 = ret:param('all')
        local a2 = ret:categoryData()
        ret:wikitext(addcategories(a1, a2))
    end
    return ret:tostring()
end

function imgarg(arg, digsite)
    if infobox.isDefined(arg) then
        return cleanimg { file = arg, width = 300, height = 300 }
    end
    return '[[File:' .. digsite[5] .. ']]'
end

function imgback(arg)
    if infobox.isDefined(arg) then
        if yesno(arg) then
            return 'infobox-imgbg'
        end
    end
    return ''
end

function typearg(arg)
    arg = arg:lower()
    return data.type[arg] or data.type.general
end

function fieldstudyarg(fieldstudy, introduction)
	if infobox.isDefined(fieldstudy) then
		return fieldstudy
	else
		return introduction
	end
end

function reportarg(report, finding)
	if infobox.isDefined(report) then
		return report
	else
		return finding
	end
end

function typedisp(type)
    return type[2]
end

function digsitearg(arg)
    arg = arg:lower()
    return data.digsite[arg] or data.digsite.none
end

function digsitedisp(digsite)
	if digsite[3] ~= nil then
    	return '[[File:' .. digsite[4] .. "|link=" .. digsite[3] .. "|20px]] [[" .. digsite[3] .. "|" .. digsite[2] .. "]]"
    else
    	return '[[File:' .. digsite[4] .. "|20px]] " .. digsite[2]
	end
end

function digsitebucket(digsite)
    return digsite[3]
end

function addcomma(number)
    if infobox.isDefined(number) then
        return commas._add(number)
    else
        return nil
    end
end

function iddisp(id)
    if infobox.isDefined(id) then
        if id:lower() ~= 'no' and id:lower() ~= 'none' then
            local r = string.gsub(id, ', *', ', ')
            return r
        elseif id:lower() == 'no' or id:lower() == 'none' then
            return 'None'
        end
    end
    return nil
end

function idbucket(id)
    if infobox.isDefined(id) then
        local r = string.gsub(id, ', *', infobox.splitpoint)
        return r
    end
    return nil
end

function structlink(id)
    if tonumber(id) ~= nil then
        return string.format('[https://chisel.weirdgloop.org/structs_rs3/index.html?type=dbrows&id=%s Dbrow]', id)
    end
    return nil
end

-- Categories
function addcategories(args, catargs)
    local ret = {}
    table.insert(ret, 'Research')

    if infobox.isDefined(args.digsite.d) then
        local digsiteCat = args.digsite.d[3]
        if digsiteCat ~= nil then
        	table.insert(ret, digsiteCat)
        end
    end

    local cat_map = {
        -- Added if the parameter has no content
        notdefined = {
            release = 'Needs release date',
            fieldstudy = 'Needs examine added',
            report = 'Needs examine added',
        },
    }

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
-- </nowiki>