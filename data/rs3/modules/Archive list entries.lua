-- <nowiki>
local p = {}

function p.main(frame)
	local title = mw.title.getCurrentTitle()
	local searchPrefix = title.text
	local links = {}
	local SEPARATOR = "§-§"

	if title.subpageText:find( "^[Aa]rchive" ) then
		searchPrefix = title.baseText
	end

	local results = frame:callParserFunction( "#dpl", {
		"",
		namespace = title.nsText,
		skipthispage = "no",
		titlematch = searchPrefix .. "/Archive %|" .. searchPrefix .. "/archive %",
		format = ",%PAGE%" .. SEPARATOR
	})

	if results then
		local numOffset = #( searchPrefix .. "/Archive " ) + 1
		if title.nsText ~= "" then
			numOffset = numOffset + #( title.nsText .. ":" )
		end

		results = mw.text.split( results, SEPARATOR, true )
		table.remove( results ) -- empty result after ending separator
		table.sort( results, function( a, b )
			a = tonumber( a:sub( numOffset ) ) or 0
			b = tonumber( b:sub( numOffset ) ) or 0
			return a < b
		end )

		for _, v in ipairs( results ) do
			-- only link to result if a number follows "Archive " in its name
			-- this mirrors the previous titleregexp behaviour from {{Archive list}}
			if tonumber( v:sub( numOffset ) ) then
				table.insert( links, string.format( "[[%s|%s]]", v, v:sub( numOffset ) ) )
			end
		end
	end

	return table.concat( links, " '''&bull;''' " )
end

return p