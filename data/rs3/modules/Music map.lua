local var = mw.ext.VariablesLua

local p = {}

function p.main( frame )
    return p._main( frame:getParent().args )
end

function p._main( args )
	-- Collect data from the Music track pages themselves
	local b = bucket("music")
		.select("map.location_json", "page_name", "json", "map.page_name_sub", "map.type", "map.page_name", "map.options", "map.key")
		.join("map", "map.key", "music.page_name")
		.limit(5000)
	if args.categories then
		local cat = args.categories:gsub("[%[%]]+", '')
		b.where(cat)
	end
	if args.bucket == 'playlist' then
	
	b.where(bucket.Or({"map.type", "playlist"}, {"map.type", "both"}))
	elseif args.bucket == 'unlock' then
	
	b.where(bucket.Or({"map.type", "unlock"}, {"map.type", "both"}))
	
	end
	local polys = b.run()
	
	mw.logObject(polys)
	
	local trackData = {}
	local hasHistoric = {}
	for _, track in ipairs(polys) do
		local mapJson = mw.text.jsonDecode(track.json or {})
		local location_hash = mw.hash.hashValue('md5', track['map.location_json'] or '')
		local trackObj = {
			['track'] = 'File:'..mapJson['file'] or 'missing file',
			['title'] = mapJson['name'] or 'missing title',
			['mapname'] = track['map.page_name_sub'],
			['pagename'] = track['map.page_name'],
			['number'] = mapJson['number'],
			['linktext'] = mw.text.jsonDecode(track['map.options'] or '{}')['linktext'],
			['filelist'] = mw.text.jsonDecode(track['map.options'] or '{}')['files'],
			['songlist'] = mw.text.jsonDecode(track['map.options'] or '{}')['songs']
		}
		if not trackData[location_hash] then
			trackData[location_hash] = {
				['tracks'] = {},
				['location_json'] = track['map.location_json'],
				['type'] = track['map.type']
			}
		end
		table.insert(trackData[location_hash]['tracks'], trackObj)
	end
	
	local noid = -1
	local tracklistNumber = 0
	local tracklist = {}
	local jsonObj = {
		type = "FeatureCollection",
		features = {},
	}
	local feat = jsonObj['features']
	for _, group in pairs(trackData) do
		local shouldDraw = true
			
		-- mw.logObject(group, "group")
		local trackLinks = {}
		local link
		if shouldDraw then
			for _, coords in ipairs(group["tracks"]) do
				-- mw.logObject(coords, "coords")
				local track = coords['track']
				local name = coords['title']
				local musicID = coords['number']
				local mapname = coords['mapname']
				local pagename = coords['pagename']
				local linktext = coords['linktext']
				local songs = coords['songlist'] or ''
				local files = coords['filelist'] or ''
				local songlist = {}
				local filelist = {}

					-- List of tracks if part of an area, or link to file with |Play track
					if mapname and mapname ~= page then
						if songs ~= '' then
for item in (songs):gmatch("([^,]+)") do
    table.insert(songlist, item)
end
for item in (files):gmatch("([^,]+)") do
    table.insert(filelist, item)
end
				songs:gsub(",",function(c) table.insert(songlist,c) end)
				files:gsub(",",function(c) table.insert(filelist,c) end)
for key, value in pairs(filelist) do
	if #filelist[key] > 2 then
    table.insert(trackLinks, "<div>[[:"..filelist[key].."|"..songlist[key].."]]</div>")
    end
end
						
						elseif string.find(mapname, 'Map') == nil then
						table.insert(trackLinks, "<div>[[:"..track.."|"..name.."]]</div>")
					end
					else
						table.insert(trackLinks, "<div>[[:"..page.."|Play track]]</div>")
					end
					if musicID then
						musicID = tonumber(musicID)
						tracklist[musicID] = {}
					else
						musicID = noid
						tracklist[musicID] = {}
						noid = noid - 1
					end
					local paren = track:find(' %(music track%)')
					local colon = track:find(':') or 0
					-- mw.logObject({mapname, track, linktext}, "mapname linktext")
					if string.find(mapname, 'Map') and linktext then
						link = string.format('[[%s|%s]]', pagename, linktext)
				--	elseif paren then
				--		base = track:sub(colon, paren)
				--		link = string.format('[[%s (music track)|%s]]', base, name and '(?)' or base)
				--	else
					--	link = string.format('[[%s|%s]]', track, name and '(?)' or track)
					end
					-- if name then
					-- 	link = string.format('[[%s|%s]] <sup>%s</sup>', page, name, link)
					-- end
					table.insert(tracklist[musicID], tracklistNumber)
				end
			end

		if shouldDraw then
			local json = group['location_json']
			if json then
				local obj = mw.text.jsonDecode(json)
				local prop = obj['properties']
				
				if prop then
					prop['title'] = link
					prop['description'] = table.concat(trackLinks, ' ')
					prop['mapID'] = "-1"
					prop['plane'] = 0
					mw.logObject(prop, 'adding prop')
					table.insert(feat, obj)
				end
				tracklistNumber = tracklistNumber + 1
			end
		end
	end
	var.vardefine('tracklist', trackdata(tracklist))
	-- mw.logObject(jsonObj)
	local jsonstr = mw.text.jsonEncode(jsonObj)
	jsonstr = jsonstr:gsub('}}', '} }'):gsub('}}', '} }') -- why?
	return jsonstr
end

function trackdata(tracklist)
	if tracklist == nil then
		return ''
	end
	local div = mw.html.create('div'):css('display', 'none')
	for track, ids in pairs(tracklist) do
		div:tag('data'):attr('value', table.concat(ids, ' ')):wikitext(track)
	end
	return tostring(div)
end

return p

--[[Debug copypaste:
="{{#tag:mapframe|"..p._main({width=1000, height=850, zoom=0, bucket="onlyhist"}).."|width=500|height=500|mapid=-1}}"
--]]