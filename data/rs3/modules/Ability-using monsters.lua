local pt = require('Module:Paramtest')
local p = {}

local function contains(table, element)
    for _, value in pairs(table) do
      if value == element then
        return true
      end
    end
    return false
  end

function p.main(frame)
	local args = frame:getParent().args
	local ability = args[1]
	local cols = args["cols"]
	local col_width = args['colWidth']

	local use_cols = pt.has_content(cols) or pt.has_content(col_width)

	if ability == nil then
		ability = mw.title.getCurrentTitle().text
	end

	local ability_list = {}

	for a in string.gmatch(ability,"([^,]+),?") do
		table.insert(ability_list, {'uses_ability', a})
	end

	local data = bucket('infobox_monster')
		.select('page_name')
		.where(bucket.Or(unpack(ability_list)))
		.limit(4000)
		.run()

	local filtered_data = {}
	for _, raw_value in ipairs(data) do
		local page = raw_value.page_name
		if not filtered_data[page] then
			table.insert(filtered_data, page)
			filtered_data[page] = true
		end
	end
	table.sort(filtered_data)

	local ret = mw.html.create('ul')

	for _, value in ipairs(filtered_data) do
		ret:tag('li'):wikitext('[['..value..']]')
	end

	if use_cols then
		ret:css({
			['column-count'] = cols,
			['column-width'] = col_width or '200px'
		})
	end

	return(ret)
end

return p