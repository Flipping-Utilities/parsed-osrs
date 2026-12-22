local p = {}

function p.invoke_main(frame)
	local args = frame:getParent().args
	return p.main(args)
end

function p.main(args, itype, singlular, plural)
	singular = singlular or 'Image'
	plural = plural or 'Images'
	local box =  "{| class=\"messagebox info fairuse\"\n"
	box = box .. "| [[File:Copyright.svg|35px|center]] || '''This " .. singular:lower() .. ", obtained outside of the ''RuneScape'' game client, is classified as a [[Wikipedia:Free content|non-free " .. singular:lower() .. "]].'''<br clear=\"all\">"
	box = box .. "<div style=\"font-size:0.85em; line-height:1.4em;\">The " .. singular:lower() .. " depicted here is subject to " .. (args.owner or "[[Wikipedia:Jagex|Jagex's]]") .. " copyright and is displayed here under the conditions of [[Wikipedia:Fair use|fair use]]."
	local link = args[1] or args.link
	if link ~= nil and string.len(link) > 0 then
		box = box .. "<br />" .. singular .. " source: " .. (args.description or "") .. " [" .. (args[1] or args.link) .. " " .. (args[1] or args.link) .. "].</div>"
	end
	box = box .. "\n|}"
	if mw.title.getCurrentTitle().namespace == 6 then
		box = box .. "[[Category:Non-free images]]"
		if itype then
			box = box .. "[[Category:" .. itype .. "]]"
		end
		if args.author then
			for author in string.gmatch(args.author, "[^,]+") do
				box = box .. "[[Category:Media created by " .. author .. "]]"
			end
		end
	end
	return box
end

function p.conceptart(frame)
	local args = frame:getParent().args
	return p.main(args, 'Concept art', 'Image', 'Images')
end

function p.model3d(frame)
	local args = frame:getParent().args
	return p.main(args, '3D models', 'Image', 'Images')
end

function p.wip_image(frame)
	local args = frame:getParent().args
	return p.main(args, 'Work in progress images', 'Image', 'Images')
end

function p.dev_image(frame)
	local args = frame:getParent().args
	return p.main(args, 'Development images', 'Image', 'Images')
end

function p.dev_video(frame)
	local args = frame:getParent().args
	return p.main(args, 'Development videos', 'Video', 'Videos')
end

return p