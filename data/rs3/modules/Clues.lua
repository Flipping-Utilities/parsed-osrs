--<nowiki>
local p = {}
local maps = require('Module:Map')

function p.temps(frame)
	local args = frame:getParent().args
	local ctype = frame.args['ctype'] or 'compass'
	return p._compscan(args, ctype)
end

function p.coords(frame)
	return p._coords(frame.args[1], frame.args[2])
end

function p._compscan(args, ctype)
	local desc = args.desc or mw.text.trim(args[1]) or 'location description missing'
	local img = args.img or mw.text.trim(args[2]) or ''
	local coords = args.coords or args[3] or 'coordinates missing'
	local group = args.group or mw.text.trim(args[4]) or ctype..'clue'
	local mapid = tonumber(args.mapID) or 28;
	local rowID = args.id or args[5]
	
	local _coords = mw.text.split(mw.text.trim(coords), '%s*,%s*')
	local x = tonumber(_coords[1])
	local y = tonumber(_coords[2])
	-- If valid coords, make maplinks
	if x and y then
		local mapImgDesc = '[[File:'..img..']]'
		if img == '' then
			mapImgDesc = '[[Special:Upload|Please upload an image!]]'
		end
		
		local pdesc = desc..'<br>('..x..','..y..')<br>'..mapImgDesc
		local margs = {
			x = x,
			y = y,
			mapID = mapid,
			plane = tonumber(_coords[3]) or 0,
			zoom = 2,
			group = group,
			etype = 'maplink',
			text = 'Show on map',
			features = 'pin',
			jagexCoords = true,
			iconWikiLink = 'Clue_Scroll_Pin-03.svg',
			iconSize = {26,42},
			iconAnchor = {13,42},
			popupAnchor = {0,-42},
			pins = { {x=x, y=y, title='Clue location', description=pdesc} }
		}
		if ctype == 'scan' then
			margs.iconWikiLink = 'Clue_Scroll_Pin-01.svg'
			margs.iconSize = {26,42}
			margs.iconAnchor = {13,42}
			margs.popupAnchor = {0,-42}
		end
		if args.aprox and args.aprox ~= '' then
			margs.text = 'Show on map (approximate)'
			margs.features = 'pin-circle'
			margs.r = 6
			margs.radius = 6
		end
		local maplink = maps.createMap(margs)
		
		coords = maplink
	end
	
	local wikiImgText = '[[File:'..img..'|300px|centre]]'
	if img == '' then
		wikiImgText = '[[Special:Upload|Please upload an image!]]'
	end
	
	if coords == '' or coords == 'coordinates missing' then
		coords = mw.title.getCurrentTitle():fullUrl("action=edit")
		coords = string.gsub(coords, ' ', '_')
		coords = string.format("<span class='plainlinks'>[%s ''Add coordinates (edit)'']</span>", coords)
	end
	
	local ret = mw.html.create('tr')
	
	if rowID then
		ret:attr('id', rowID)
	end
	
	ret	:tag('td'):wikitext(desc..'<br>'..coords):done()
		:tag('td'):wikitext(wikiImgText)
		
	local bucket_desc = mw.text.killMarkers(desc)
	local bucket_json = {
		id = rowID,
		title = args.title or rowID,
		desc = bucket_desc,
		img = img,
		plane = tonumber(_coords[3]) or 0,
		mapID = mapid,
		group = group,
		['clue type'] = ctype
	}
	if x and y then
		bucket_json.x = x
		bucket_json.y = y
	end
	if args.aprox and args.aprox ~= '' then
		bucket_json.aprox = true
	end
	bucket('clue').put({ json = mw.text.jsonEncode(bucket_json) })
	
	return ret
end

function p.convertDegMin(ns, ndeg, nmin, ew, edeg, emin)
	if string.lower(ns) == 'n' or string.lower(ns) == 'north' then
		ns = -1
	end
	if not tonumber(ns) then
		ns = 1
	end
	if string.lower(ew) == 'w' or string.lower(ew) == 'west' then
		ew = -1
	end
	if not tonumber(ew) then
		ew = 1
	end
	
	local x = ew * (32 * edeg + math.ceil(emin * 8 / 15)) + 2440
	local y = ns * (32 * ndeg + math.ceil(nmin * 8 / 15)) + 3161
	
	return {x,y}
end

function p._coords(_coordstr,img)
	coordstr = string.lower(_coordstr)
	
	local oldcoords = {}
	if string.find(coordstr, 'degree') then
		local i = 0
		for degstring in string.gmatch(coordstr, '%d%d%s*degree' ) do
			local num = string.match(degstring, '%d%d')
			if i == 0 then
				oldcoords.ndeg = num
			else
				oldcoords.edeg = num
			end
			i = i + 1
		end
		i = 0
		for minstring in string.gmatch(coordstr, '%d%d%s*minutes' ) do
			local num = string.match(minstring, '%d%d')
			if i == 0 then
				oldcoords.nmin = num
			else
				oldcoords.emin = num
			end
			i = i + 1
		end
		if string.find(coordstr, 'north') then
			oldcoords.ns = 1
		else
			oldcoords.ns = -1
		end
		if string.find(coordstr, 'east') then
			oldcoords.ew = 1
		else
			oldcoords.ew = -1
		end
	else
		local i = 0
		for degmin in string.gmatch(coordstr, '%d%d%.%d%d' ) do
			if i == 0 then
				oldcoords.ndeg = string.match(degmin, '%d%d%.')
				oldcoords.nmin = string.match(degmin, '%.%d%d')
			else
				oldcoords.edeg = string.match(degmin, '%d%d%.')
				oldcoords.emin = string.match(degmin, '%.%d%d')
			end
			i = i + 1
		end
		if string.find(coordstr, 'N') then
			oldcoords.ns = 1
		else
			oldcoords.ns = -1
		end
		if string.find(coordstr, 'E') then
			oldcoords.ew = 1
		else
			oldcoords.ew = -1
		end
	end
	
	local converted, coords = pcall(p.convertDegMin, oldcoords.ns, oldcoords.ndeg, oldcoords.nmin, oldcoords.ew, oldcoords.edeg, oldcoords.emin)
	if not converted then
		return 'invalid coordinates '..tostring(coords)
	end
	
	local bucket_json = {
		id = oldcoords.ndeg,
		title = _coordstr,
		-- desc = _coordstr..'<br>[[File:'..img..']]',
		img = img,
		plane = 0,
		mapID = 28,
		x = coords[1],
		y = coords[2],
		group = 'cclue',
		['clue type'] = 'coordinate'
	}
	bucket('clue').put({ json = mw.text.jsonEncode(bucket_json) })
	
	local desc = _coordstr..'<br>('..coords[1]..','..coords[2]..')<br>[[File:'..img..']]'
	local margs = {
			x = coords[1],
			y = coords[2],
			mapID = 28,
			plane = 0,
			zoom = 2,
			group = 'cclue', 
			etype = 'maplink',
			text = 'Show on map',
			features = 'pin',
			jagexCoords = true,
			iconWikiLink = 'Clue_Scroll_Pin-02.svg',
			iconSize = {26,42},
			iconAnchor = {13,42},
			popupAnchor = {0,-42},
			pins = { {x=coords[1], y=coords[2], title='Coordinate clue location', description=desc} }
		}
	return maps.createMap(margs)
end

return p
--</nowiki>