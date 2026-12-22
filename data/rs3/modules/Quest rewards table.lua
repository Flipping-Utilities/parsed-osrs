require('Module:Mw.html extension')
local Tables = require('Module:Tables')

local p = {}

function p.rewards(q_or_mq)
	local header_string = ""
	if q_or_mq == "quest" then header_string = "Quest"
	else header_string = "Miniquest"
	end
	local ret = mw.html.create('table')
		:addClass("wikitable sortable sticky-header lighttable")
	
	local b = bucket('quest_rewards')
		.select('page_name', 'quest_points', 'rewards')
		.where('Category:'..header_string..'s')
		.orderBy('page_name')
	
	if header_string == "Quest" then
		b.where('quest_points', '>', 0)
	end

	local data = b.run()
	local header = {
		header_string,
		"Quest points",
		"Rewards"
	}
	Tables._row(ret:tr(), header, true)
	
	for _, line in ipairs(data) do
		local quest_points = 0
		local rewards = ""
		if line.rewards then rewards = "\n"..line.rewards.."\n"
		else rewards = {text="<small>N/A</small>", class="table-na"} end
		if line.quest_points then quest_points = line.quest_points end
		local row = {
			{text="[["..line.page_name.."]]",attr={["data-sort-value"]=line.page_name}},
			quest_points,
			rewards
		}
		Tables._row(ret:tr(), row, false)
	end
	return ret
end

function p.music(q_or_mq)
	local header_string = ""
	if q_or_mq == "quest" then header_string = "Quest"
	else header_string = "Miniquest"
	end
	local ret = mw.html.create('table')
		:addClass("wikitable sortable sticky-header lighttable")

	local b = bucket('quest_rewards')
		.select('page_name', 'music')
		.where('Category:'..header_string..'s')
		.where('music', '!=', bucket.Null())
		.orderBy('page_name')

	local data = b.run()
	local header = {
		header_string,
		"Music"
	}
	Tables._row(ret:tr(), header, true)
	
	for _, line in ipairs(data) do
		local row = {
			{text="[["..line.page_name.."]]",attr={["data-sort-value"]=line.page_name}},
			"\n"..line.music.."\n"
		}
		Tables._row(ret:tr(), row, false)
	end
	return ret
end

-- Uh oh this is a set cover problem
function p.simple_music_list()
	local b = bucket('quest_rewards')
	.select('page_name', 'music')
	.where('music', '!=', bucket.Null())
	.where(bucket.Or({'Category:Quests'}, {'Category:Miniquests'}))
	.where(bucket.Not(bucket.Or(
		{"Category:Removed content"},
		{"Category:Future content"},
		{"Category:Beta content"}
	)))
	.orderBy('page_name')
	local data = b.run()	
	local out_table = {}
	
	for i, line in ipairs(data) do
		local stripped_page_name = line.page_name:gsub("%(quest%)", "")
		out_table[i] = "* [["..stripped_page_name.."]]"
	end
	
	return table.concat(out_table, "\n")
end

function p.main(frame)
	local args = frame:getParent().args
	local rewards_or_music = (args[1] or 'rewards'):lower()
	local quest_or_miniquest = (args[2] or 'quest'):lower()
	local ret = {}
	if rewards_or_music == 'rewards' then
		ret = p.rewards(quest_or_miniquest)
	else
		ret = p.music(quest_or_miniquest)
	end
	return ret
end

return p