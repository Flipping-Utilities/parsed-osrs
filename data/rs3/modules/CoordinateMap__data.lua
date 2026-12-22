--[[
	mapid = {
		name = 'Mapname', -- Name of map. Images must be named "Mapname 0.png" etc.
		tilesx = 0, -- Total number of tiles horizontally
		tilesy = 0, -- Total number of tiles vertically
		tilewidth = 0, -- Width of each tile
		tileheight = 0, -- Height of each tile
		blanktiles = {}, -- Which tiles are a single solid color (e.g. sea tiles)
		blankcolor = 'black' -- Color of the blank tiles
	}
]]--

return {
	worldmap = {
		name = 'Worldmap',
		tilesx = 15,
		tilesy = 13,
		tilewidth = 512,
		tileheight = 512,
		blanktiles = {
			0, 1, 2, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 26, 27, 28, 29,
			42, 43, 44, 58, 59, 60, 74, 88, 89, 103, 104, 118, 119, 156, 161,
			162, 164, 165, 166, 167, 172, 176, 177, 178, 179, 180, 181, 182,
			183, 187, 188, 189, 190, 191, 192, 193, 194
		},
		blankcolor = '#868f9c'
	},
	keldagrim = {
		name = 'Keldagrim map',
		tilesx = 1,
		tilesy = 1,
		tilewidth = 509,
		tileheight = 770,
		blanktiles = {},
		blankcolor = '#000'
	}
}