-- <nowiki>
local p = {}

local data = mw.loadData('Module:Infobox Blueprint/data')

local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local cleanimg = require('Module:Clean image').clean
local infobox = require('Module:Infobox')

function p.main(frame)
    local args = frame:getParent().args
    local ret = infobox.new(args)

    ret:defineParams {
        { name = 'name', func = 'name' },
        { name = 'image', func = { name = imgarg, params = { 'image' }, flag = { 'd' } } },
        { name = 'release', func = 'release' },
        { name = 'removal', func = 'removal' },
        { name = 'description', func = { name = 'has_content', params = { 'description' }, flag = { 'd' } } },
        { name = 'type', func = { name = typearg, params = { 'type' }, flag = 'd' } },
        { name = 'technology', func = { name = technologyarg, params = { 'technology' }, flag = 'd' }, dupes = true },
        { name = 'technologydisp', func = { name = technologydisp, params = { 'technology' }, flag = 'd' } },
        { name = 'technologybucket', func = { name = technologybucket, params = { 'technology' }, flag = 'd' } },
        { name = 'tier', func = { name = 'numbers', params = { 'tier' }, flag = 'd' } },
        { name = 'dbrowid', func = { name = iddisp, params = { 'dbrowid' }, flag = 'p' } },
        { name = 'dbrowidbucket', func = { name = idbucket, params = { 'dbrowid' }, flag = 'p' } },
        { name = 'structlink', func = { name = structlink, params = { 'dbrowid' } } },
        { name = 'bucketarg', func = { name = bucketarg, params = {
            'name', 'image', 'type', 'technology', 'tier', 'description', 'dbrowid' },
            flag = 'd' } },
    }

    ret:useBucket('infobox_blueprint', {
    	name = 'name',
    	technologybucket = 'technology',
    	type = 'type',
        bucketarg = 'json',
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

    ret:defineName('Infobox Blueprint')
    ret:addClass('infobox-blueprint')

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

    -- PARAMETER: description
    ret:addRow {
        { tag = 'th', content = 'Description', colspan = '8' },
        { tag = 'argd', content = 'description', colspan = '12' }
    }

    -- PARAMETER: type
    ret:addRow {
        { tag = 'th', content = 'Type', colspan = '8' },
        { tag = 'argd', content = 'type', colspan = '12' }
    }

    -- PARAMETER: technology
    local has_technology = ret:paramDefined('technology', 'all')
    if has_technology then
        ret:addRow {
            { tag = 'th', content = '[[Technology trees|Technology]]', colspan = '8' },
            { tag = 'argd', content = 'technologydisp', colspan = '12' }
        }
    end

    -- PARAMETER: tier
    local has_tier = ret:paramDefined('tier', 'all')
    if has_tier then
        ret:addRow {
            { tag = 'th', content = 'Tier', colspan = '8' },
            { tag = 'argd', content = 'tier', colspan = '12' }
        }
    end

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

function imgarg(arg)
    if infobox.isDefined(arg) then
        return cleanimg { file = arg, width = 100, height = 100 }
    end
    return nil
end

function typearg(arg)
    arg = arg:lower()
    return data.type[arg]
end

function technologyarg(arg)
    if not infobox.isDefined(arg) then
        return data.technology.none
    end

    arg = arg:lower()
    if yesno(arg) or
        arg == 'none' or
        arg == 'n/a' then
        return 'N/A'
    end

    return data.technology[arg]
end

function technologydisp(technology)
    return technology[1]
end

function technologybucket(technology)
    return technology[2]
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

-- bucket JSON
local function to_json_value(value, default)
    if infobox.isDefined(value) then
        return value
    else
        return default
    end
end

function bucketarg(name, image, typ, technology, tier, description, dbrowid)
    local toJSON = {
        name = to_json_value(name),
        image = to_json_value(image),
        type = to_json_value(typ),
        technology = to_json_value(technology),
        tier = to_json_value(tier),
        description = to_json_value(description),
        id = to_json_value(dbrowid),
    }

    for k, v in pairs(toJSON) do
        if v == '' or (type(v) == 'string' and string.find(v, 'action=edit')) then
            toJSON[k] = nil
        end
    end

    return mw.text.killMarkers(mw.text.jsonEncode(toJSON))
end

-- Categories
function addcategories(args, catargs)
    local ret = {}
    table.insert(ret, 'Blueprints')

    local cat_map = {
        -- Added if the parameter has no content
        notdefined = {
            release = 'Needs release date',
            description = 'Needs examine added',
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