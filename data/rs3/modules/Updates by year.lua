require('Module:Mw.html extension')
local lang = mw.getContentLanguage()
local p = {}

local function clean_link(link_with_namespace)
    if not link_with_namespace or type(link_with_namespace) ~= "string" then
        return link_with_namespace
    end
    -- Check for "Update:" at the beginning of the string (case insensitive)
    -- and remove it along with any following whitespace
    local pattern = "^[Uu][Pp][Dd][Aa][Tt][Ee]:%s*"
    local stripped_link = link_with_namespace:gsub(pattern, "")
    local out_str = "[["..link_with_namespace.."|"..stripped_link.."]]"
    return out_str
end

local function bucket_dates(year)
	local data = bucket('update')
		.where({'year',year})
		.select('page_name', 'date', 'year', 'month', 'day', 'type')
		.orderBy('date','desc')
		.run()
	local out_data = {}
	for _,update in ipairs(data) do
		if not out_data[update.month] then
			out_data[update.month] = {}
		end
		if not out_data[update.month][update.day] then
			out_data[update.month][update.day] = {}
		end
		table.insert(out_data[update.month][update.day],update)
	end
	return out_data
end

function p.year(frame)
	return p._year(frame:getParent().args)
end

function p._year(args)
	local year = args[1] or mw.title.getCurrentTitle().text
	local data = bucket_dates(year)
	local ret = mw.html.create('div')
		:wikitext('Titles in bold indicate a [[Game updates|game update]].')

	for m=12,1,-1 do
		if data[m] then
			ret:tag('h2')
				:wikitext(lang:formatDate('F',('%s-%s-%s'):format(year,m,1)))
			:done()
			local tab = mw.html.create('table')
				:addClass('wikitable')
				:tag('tr')
					:tag('th')
						:attr{width=100}
						:wikitext('Date')
					:done()
					:tag('th')
						:attr{width=500}
						:wikitext('Update')
					:done()
				:done()
			for d = 31,1,-1 do
				if data[m][d] then
					for i,update in ipairs(data[m][d]) do
						tab:tag('tr')
							:IF(i==1)
								:tag('td')
									:attr{rowspan=#data[m][d]}
									:wikitext(('[[%s]]'):format(lang:formatDate('j F',('%s-%s-%s'):format(year,m,d))))
								:done()
							:END()
							:tag('td')
								:wikitextIf(update.type~='Game update',string.format('%s', clean_link(update.page_name)))
								:wikitextIf(update.type=='Game update',string.format('\'\'\'%s\'\'\'', clean_link(update.page_name)))
							:done()
						:done()
					end
				end
			end
			tab:done()
			ret:node(tab)
		end
	end

	return ret
end

return p