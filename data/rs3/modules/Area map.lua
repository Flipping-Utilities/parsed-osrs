-- <nowiki>
local maps = require('Module:Map')
local hc = require('Module:Paramtest').has_content

local p = {}
local bounds = { {0,0}, {6500,0}, {6500,13000}, {0,13500}, {0,0} }
local out_style = {
	['fill'] = '#000',
	['fill-opacity'] = 0.5,
	['stroke'] = '#000',
	['stroke-opacity'] = 1,
	['stroke-width'] = 1
}
local in_style = {
	['fill-opacity'] = 0
}

local function parseCoords(args)
	-- Parse unnamed args
	local coords = {}
	local rng = {
		xmin = 10000000,
		xmax = -10000000,
		ymin = 10000000,
		ymax = -10000000
	}
	local i,cnt = 1,0
	while (args[i]) do
		local v = mw.text.trim(args[i])
		if hc(v) then
			local pin = {}
			for u in mw.text.gsplit(v, '%s*,%s*') do
				u = tonumber(u, 10)
				if u or u == 0 then
					table.insert(pin, u)
				end
			end
			if #pin >= 2 then
				table.insert(coords, pin)
				cnt =  cnt + 1
				if pin[1] > rng.xmax then
					rng.xmax = pin[1]
				end
				if pin[1] < rng.xmin then
					rng.xmin = pin[1]
				end
				if pin[2] > rng.ymax then
					rng.ymax = pin[2]
				end
				if pin[2] <  rng.ymin then
					rng.ymin = pin[2]
				end
			end
		end
		i =  i + 1
	end

	if cnt < 3 then
		error( string.format('Invalid number of coordinates, %s provided but at least 3 are required.', cnt) )
	end

	local centerX = math.floor( (rng.xmin + rng.xmax)/2 )
	local centerY = math.floor( (rng.ymin + rng.ymax)/2 )

	local rangeX = math.floor( rng.xmax - rng.xmin )
	local rangeY = math.floor( rng.ymax - rng.ymin )

	return { coords=coords, pcount=cnt, center={ centerX,centerY}, range={rangeX,rangeY} }
end

function p.main(frame)
	local args = frame:getParent().args

	local pcoords = parseCoords(args)
	if args.center and hc(args.center) then
		local xy = mw.text.split(args.center, '%s*,%s*')
		local x = tonumber(xy[1])
		local y = tonumber(xy[2])
		if x then args.x = x end
		if y then args.y = y end
	end
	if type( tonumber(args.x) ) ~= 'number' then args.x = pcoords.center[1] end
	if type( tonumber(args.y) ) ~= 'number' then args.y = pcoords.center[2] end
	if args.dimensions then
		local xy = mw.text.split(args.dimensions, '%s*,%s*')
		local x = tonumber(xy[1])
		local y = tonumber(xy[2])
		if x then args.width = x end
		if y then args.height = y end
	elseif args.size then
		local xy = mw.text.split(args.size, '%s*,%s*')
		local x = tonumber(xy[1])
		local y = tonumber(xy[2])
		if x then args.width = x end
		if y then args.height = y end
	end

	if type( tonumber(args.mapID) ) ~= 'number' then
		args.mapID = 28
	end
	args.plane = tonumber(args.plane) or 0

	local featCol = {}
	local opts = { mapID = args.mapID, plane = args.plane }
	-- Outer polygon
	local outCoords = {
		mw.clone( bounds ),
		mw.clone( pcoords.coords )
	}
	table.insert(featCol, maps.featComplPolygon(out_style, opts, outCoords))

	-- Inner polygon
	local inCoords = { mw.clone( pcoords.coords ) }
	local inOpts = mw.clone( opts )
	local ftargs = mw.clone( in_style )
	if args.title and hc(args.title) then
		ftargs.title = args.title
	else
		ftargs.title = mw.title.getCurrentTitle().text
	end
	if args.description and hc(args.description) then
		ftargs.description = args.description
	end
	table.insert(featCol, maps.featComplPolygon(ftargs, inOpts, inCoords))

	local ftjson = {
		type = 'FeatureCollection',
		features = featCol
	}
	-- mw.logObject(ftjson)

	args.x_range = pcoords.range[1]
	args.y_range = pcoords.range[2]

	-- Create map element
	return maps.createFeatMap(args, ftjson)
end

--[=[
mw.log( p.main( { getParent = function() return { args = {
  [1] = '3200,3195',
  [2] = '3237,3189',
  [3] = '3254,3189',
  [4] = '3254,3216',
  [5] = '3243,3219',
  [6] = '3230,3268',
  title = '[[Template:Area map]]',
  nopreprocess = 't'
} } end } ) )
--]=]

return p