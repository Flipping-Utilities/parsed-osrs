local xpjson = '[ 47, 48, 50, 51, 52, 71, 72, 73, 75, 76, 78, 79, 80, 81, 83, 104, 106, 109, 112, 115, 118, 120, 123, 125, 128, 139, 142, 145, 149, 152, 155, 158, 161, 164, 167, 179, 184, 188, 193, 197, 202, 206, 210, 214, 217, 230, 235, 238, 241, 242, 254, 259, 263, 266, 268, 283, 289, 294, 297, 299, 339, 350, 358, 364, 367 ]'
local xp = mw.text.jsonDecode(xpjson)

local levelsjson = '[ 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60, 61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 91, 92, 93, 94, 95, 96, 97, 98, 99 ]'
local levels = mw.text.jsonDecode(levelsjson)

local helper = require('Module:Chart data')

local palette = "spring_pastels"
local colors = {
	tostring(helper.colorPalettes[palette][1]:fade(0.2)),
	tostring(helper.colorPalettes[palette][1]),
}

local data = {
	type = 'scatter',
	data = {
		datasets = {
			{
				label = 'Experience Reward per Point',
				showLine = true,
				fill = false,
				backgroundColor = colors[1],
				borderColor = colors[2],
				data = helper.convertToXYFormat(xp, levels)
			}
		}
	},
	options = {
		maintainAspectRatio = false,
		tooltips = {
			mode = 'x',
			position = 'nearest',
			intersect = false
		},
		scales = {
			x = {
				min = 35,
				max = 99,
				scaleLabel = {
					display = true,
					labelString = 'Level'
				}
			},
			y = {
				scaleLabel = {
					display = true,
					labelString = 'Experience'
				}
			}
		}
	}
}

return data