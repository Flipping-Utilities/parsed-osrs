
-- Main but without the count wrapper, for investigating things
function p._list()
	local args = {
		[1] = "",
		f2p = "no",
		format = "yes",
		includechildren = "yes"
	}

	local achievement_category = args[1] or ""
	local is_f2p = tostring(args.f2p or "no"):lower()
	is_f2p = (is_f2p ~= "no" and is_f2p ~= "false")
	local is_format = tostring(args.format or "yes"):lower()
	is_format = (is_format == "yes" or is_format == "true")
    local is_children = tostring(args.includechildren or "yes"):lower()
	is_children = (is_children == "yes" or is_children == "true")
	
	local not_cat_str = Array.map(not_cats, function (cat) return {bucket.Not("Category:"..cat)} end)

	local query = bucket("achievement")
		.select('page_name', 'is_members_only', 'maincategory', 'subcategory', 'subsubcategory', 'json')
		.where(bucket.And(not_cat_str))
		.where(get_category_name(achievement_category))
		.limit(5000)
	
	if not is_children then
		query.where({subcategory=bucket.Null(), subsubcategory=bucket.Null()})
	end
	
	if is_f2p then
		-- If we're querying only f2p, find the achievements for which is_members_only is false
		query.where('is_members_only', not is_f2p)
	end
	
	-- Last thing to do is filter out the inactive ones that 
	
    local data = query.run()
  	local list = Array.map(data, function (cheevo) return cheevo.page_name end)
  	mw.log(#list)
end

function p._tests()
	local category = "Feats"
	local test_1_args, test_2_args, test_3_args, test_4_args = {category}, {category}, {category}, {category}
	mw.log("Base case:")
	mw.log(p._main(test_1_args))
	test_2_args.f2p = "yes"
	mw.log("F2p only:")
	mw.log(p._main(test_2_args))
	test_3_args.includechildren = "no"
	mw.log("Don't include children:")
	mw.log(p._main(test_3_args))
	test_4_args.format = "no"
	mw.log("Don't format (only appears to do anything if there would be a comma):")
	mw.log(p._main(test_4_args))
end