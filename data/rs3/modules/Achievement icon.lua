local p = {}

local userError = require("Module:User error")

local function query_achievement(cheevo)
	local query = bucket("achievement")
		.select('page_name', 'name', 'icon')
		.where(bucket.Or({ 'page_name', cheevo }, { 'name', cheevo }))

	local bucketdata = query.run()
	if #bucketdata == 0 then
		return nil
	else
		return bucketdata[1]
	end
end

function p.main(frame)
	local args = frame:getParent().args

	local cheevo = args[1] or ''

	return p._main(cheevo)
end

function p._main(cheevo)
	local achievement = query_achievement(cheevo)
	if achievement == nil then
		return userError('Not a valid achievement name: ' .. cheevo) .. '[[Category:Erroneous parameter]]'
	end

	local ret = mw.html.create('span')
		:addClass('skillreq')
		:css('white-space', 'nowrap')
		:wikitext(string.format('[[File:%s|21x21px|link=%s|alt=%s]] [[%s|%s]]', achievement.icon, achievement.page_name, achievement.name, achievement.page_name, achievement.name))
	:done()

	return tostring(ret)
end

return p