local locLine = require('Module:LocLine')._main
local params = require('Module:Paramtest')

local p = {}

local extracted_comma_tbl = {}
local extracted_comma_idx = 0
local function extract_comma_in_parentheses(content)
    extracted_comma_idx = extracted_comma_idx + 1
    local key = '%EXTRACTED_COMMA_' .. extracted_comma_idx .. '%'
    extracted_comma_tbl[key] = content
    return key
end

local function put_back_comma_in_parentheses(content)
    local extract = extracted_comma_tbl[content]
    if extract == nil then
        return content
    else
        return extract
    end
end

local function replace_comma_in_parentheses(original)
    return mw.ustring.gsub(original, "([^,]-%b())", extract_comma_in_parentheses)
end

function p.main(frame)
    local args = frame:getParent().args

    local bucketSubNameText = ''
    local version = params.default_to(args.version, 'DEFAULT')
    if version ~= 'DEFAULT' then
        bucketSubNameText = replace_comma_in_parentheses(version)
    end

    local bucketSubNames = mw.text.split(bucketSubNameText, '%s*,%s*')
    for _, bucketSubName in ipairs(bucketSubNames) do
        bucketSubName = put_back_comma_in_parentheses(bucketSubName)
        bucket('fishingspotlocline').sub(bucketSubName).put({ location = args.loc, json = mw.text.jsonEncode(args) })
    end

    return locLine(args, { icon = 'bluePin', ptype = 'object' })
end

return p