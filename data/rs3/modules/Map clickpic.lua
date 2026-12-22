-- <pre>

local p = {}

p.pics = mw.loadData("Module:Map clickpic/data");

function p.main(frame)
	local args = frame:getParent().args
	local map_icon = args[1] or ''
	return p._main(map_icon)
end

function p.filelink(map_icon)
	local file
	local link
	local txt
	local art
	local map_icon_under = string.gsub(map_icon, "%s+", "_"):lower()
	for _, v in ipairs(p.pics) do
		local link_under = string.gsub(v.link, "%s+", "_"):lower()
		if link_under == map_icon_under then
			file = v.image or ""
			link = v.link or ""
			txt = v.txt or nil
			art = v.art or nil
		elseif not (v.alias == nil) then
			for _, w in ipairs(v.alias) do
				local alias_under = string.gsub(w, "%s+", "_"):lower()
				if alias_under == map_icon_under then
					file = v.image or ""
					link = v.link or ""
					txt = v.txt or nil
					art = v.art or nil
				end
			end
		end
	end
	if type(map_icon) == 'string' and (file or link) then
		return {file, link, txt, art}
	else
		return ""
	end
end

function p._main(map_icon)
	local filelink = p.filelink(map_icon);
	if type(filelink) ~= "table" then
		return ""
	end

	local file = filelink[1] or ""
	local link = filelink[2] or ""
	if file ~= "" then
		return "[[File:" .. file .. " map icon.png|21px|link=" .. link .. "|alt=" .. link .. "]]"
	else
		return ""
	end
end

return p