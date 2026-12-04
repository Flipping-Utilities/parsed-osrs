local lang = mw.language.getContentLanguage()

local p = {}

function p.main()
	local data = bucket("poll_question")
		.join("poll", "poll.page_name", "poll_question.page_name")
		.select("page_name", "question_text", "answer", "votes", "poll.id", "poll.start_date")
		.where("poll.archive", false)
		.where(bucket.Or({"poll.poll_type", "lock-in"}, {"poll.poll_type", "greenlight"}))
		.limit(5000)
		.orderBy("poll.id", "desc")
		.run()
	
	local out = {}
	
	local page_name, question_text, answer, votes, start_date, poll_id, poll_date
	local yes_votes, no_votes, yes_ratio
	for _, row in ipairs(data) do
		answer = row["answer"]
		
		if #answer == 2 or #answer == 3 then
			if answer[1] == "Yes" and answer[2] == "No" and (answer[3] == nil or answer[3] == "Skip question" or answer[3] == "Skip" or answer[3] == "Skipped") then
				votes = row["votes"]
				yes_votes = votes[1]
				no_votes = votes[2]
				yes_ratio = yes_votes / (yes_votes + no_votes)
				
				poll_id = row["poll.id"]
				if (yes_ratio >= 0.65 and yes_ratio < 0.75 and poll_id <= 1649) or (yes_ratio >= 0.65 and yes_ratio < 0.7 and poll_id > 1649) then
					poll_date = lang:formatDate('Y-m-d', row["poll.start_date"])
					table.insert(out, table.concat({
						string.format("|[[%s|%s]]", row["page_name"], row["page_name"]:gsub("^Poll:", "")),
						string.format('<span style="white-space: nowrap;">%s</span>', poll_date),
						row["question_text"],
						string.format("%.2f%%", yes_ratio * 100)
					}, " || "))
				end
			end
		end
	end
	
	return table.concat(out, "\n|-\n")
end

return p