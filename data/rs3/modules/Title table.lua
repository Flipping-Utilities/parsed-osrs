local datesort = require("Module:Datesort")
local rgb_to_hsl = require("Module:Color convert")._rgb_to_hsl
local p = {}

function hex_rgb_to_hsl(hex_code)
	if hex_code:len() == 3 then
		local r,g,b = hex_code:match("^(.)(.)(.)$")
		hex_code = r..r..g..g..b..b
	end
	local r_hex, g_hex, b_hex = hex_code:match("^(%x%x)(%x%x)(%x%x)$")
	if not (r_hex and g_hex and b_hex) then
		return nil
	end
	
	return rgb_to_hsl(tonumber(r_hex, 16), tonumber(b_hex, 16), tonumber(g_hex, 16))
end

function p.main(frame)
	local args = frame:getParent().args
	local title_cat = args["category"]
	
	local query = bucket('infobox_title')
		.select('page_name', 'json')
		.where(bucket.Not('Category:Future content'))
		.where(bucket.Not('Category:Pages using information from game APIs or cache'))
		.limit(5000)
	if title_cat then
		query.where('Category:'..title_cat)
	end
	local data = query.run()
	
	local tbl = mw.html.create("table")
		:addClass("wikitable sticky-header lighttable sortable autosort=1,a")
	local tr = tbl:tag('tr')
	
	tr:tag('th'):wikitext("Title")
	tr:tag('th'):wikitext("Hue")
	tr:tag('th'):wikitext("Members")
	tr:tag('th'):wikitext("Source")
	tr:tag('th'):wikitext("Source notes")
	if title_cat == nil then
		tr:tag('th'):wikitext("Category")
	end
	tr:tag('th'):wikitext("Hidden")
	tr:tag('th'):wikitext("Position")
	tr:tag('th'):wikitext("Release")

	for _, row in ipairs(data) do
		local line = mw.text.jsonDecode(row.json)
		
		local name_sort_value = line.name:lower():gsub('of the ',''):gsub('the ',''):gsub('of ','')
		
		local release_sort_value = datesort._parse(line.release:gsub('%b()', ''))
		
		if line.hidden == '' then
			line.hidden = 'No'
		end
		
		local hex_code = line.title:lower():match("color:#(%x%x%x%x%x%x)") or line.title:lower():match("color:#(%x%x%x)")
		local hsl = hex_rgb_to_hsl(hex_code or '')
		local bg_col = hex_code and '#'..hex_code or 'transparent'
		local hue_sort = 'Error'
		if hsl then
			-- Use H;L;S for sorting, this seems to work better than HSL. Also classify L>93 and S<10 as greys (subjective thresholds)
			local h_adj = (hsl[2] < 10 or hsl[3] > 93) and tonumber('-nan') or hsl[1]
			hue_sort = string.format("h=% 4d;l=% 5.1f;s=% 5.1f", h_adj, hsl[3], hsl[2])
		end

		tr = tbl:tag('tr'):attr('data-rowid', line.name)
		tr:tag('td'):wikitext('[['..row.page_name..'|'..line.title..']]'):attr('data-sort-value', name_sort_value)
		tr:tag('td'):css('background-color', bg_col):attr('data-sort-value', hue_sort)	--:wikitext(tostring(hsl[1])=='-nan' and 'N/A' or hsl[1]):css{['color']=(hsl[3] > 49 and 'black' or 'white'), ['text-align']='right'}
		tr:tag('td'):wikitext(line.members)
		tr:tag('td'):wikitext(line.source)
		tr:tag('td'):wikitext(line.notes)
		if title_cat == nil then
			tr:tag('td'):wikitext(line.category)
		end
		tr:tag('td'):wikitext(line.hidden)
		tr:tag('td'):wikitext(line.position)
		tr:tag('td'):wikitext(line.release):attr('data-sort-value', release_sort_value)
	end
	return string.format(
		"There %s %d title%s%s.\n%s",
		#data == 1 and "is" or "are",
		#data,
		#data == 1 and "" or "s",
		title_cat and " in this category" or "",
		tostring(tbl:allDone())
	)
end

return p