local p = {}
local map = require('Module:Array').map
local yesno = require('Module:Yesno')
local add_commas = require('Module:Addcommas')._add

local categories_to_exclude = {
	"Removed content",
	"Future content",
	"Beta content",
	"Path-only achievements",
	"Quest-only achievements",
	"Achievements with ironman specific variants",
	"Uncategorised achievements",
	"Inactive achievements", -- thanks Salix
	"Milestone achievements" -- thanks again Salix
}

-- Defaults to:
--- Category:"" (all achievements)
--- F2p only: false
--- Is formatted: true
--- Includes children: true
local function parse_args(args)
	return {
		achievement_category = args[1] or "",
		f2p_only = yesno(args.f2p or false),
		is_children = yesno(args.includechildren or true),
		is_format = yesno(args.format or true)
	}
end

local function format_output(is_format, return_val)
	return is_format and add_commas(return_val) or return_val
end

-- Turn the achievement category field into a category string
local function get_category_name(achievement_category)
	if achievement_category == "" then
		return "Category:Achievements"
	end

	-- There is one weirdly named achievement category that gets used in several counts
	if achievement_category == "Achievements with a RuneScore of 0" then
		return "Category:" .. achievement_category
	end

	return "Category:" .. achievement_category .. " achievements"
end

function p.query_for_data(achievement_category, f2p_only, is_children)
	local not_categories = map(categories_to_exclude, function (cat) return {bucket.Not("Category:"..cat)} end)

	local query = bucket("achievement")
		.select('page_name', 'is_members_only', 'subcategory', 'subsubcategory', 'runescore')
		.where(bucket.And(not_categories))
		.where(get_category_name(achievement_category))
		.limit(5000)
	
	if f2p_only then
		query.where('is_members_only', not f2p_only)
	end

	if not is_children then
		query.where({subcategory=bucket.Null(), subsubcategory=bucket.Null()})
	end
	
	return query.run()
end


function p.main(frame)
	local args = parse_args(frame:getParent().args)
	local data = p.query_for_data(args.achievement_category, args.f2p_only, args.is_children)

	local count = #data
	return format_output(args.is_format, count)
end

function p.score(frame)
	local args = parse_args(frame:getParent().args)
	local data = p.query_for_data(args.achievement_category, args.f2p_only, args.is_children)

	local runescore = 0
	for _, cheevo in ipairs(data) do
		runescore = runescore + cheevo.runescore
	end
	return format_output(args.is_format, runescore)
end

return p