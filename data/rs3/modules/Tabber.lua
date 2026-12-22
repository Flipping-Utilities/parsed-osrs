local tabber = {}

function tabber.main(args)
	local tabber_content = {}
	for _,pair in ipairs(args) do
		table.insert(tabber_content, pair.name.."="..pair.content)
	end
	return mw.getCurrentFrame():extensionTag('tabber', table.concat(tabber_content, "|-|"))
end

return tabber