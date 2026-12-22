local js = '{"bass": [81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46, 81.46], "mackerel": [11.91, 12.15, 12.64, 13.12, 13.61, 14.10, 14.58, 14.83, 15.31, 15.80, 16.29, 16.77, 17.26, 17.50, 17.99, 18.48, 18.96, 19.45, 19.93, 20.18, 20.66, 21.15, 21.64, 22.12, 22.61, 22.85, 23.34, 23.83, 24.31, 24.80, 25.29, 25.53, 26.02, 26.50, 26.99, 27.47, 27.96, 28.20, 28.69, 29.18, 29.66, 30.15, 30.64, 30.88, 31.37, 31.85, 32.34, 32.83, 33.31, 33.80, 34.04, 34.53, 35.01, 35.50, 35.99, 36.47, 36.72, 37.20, 37.69, 38.18, 38.66, 39.15, 39.39, 39.88, 40.37, 40.85, 41.34, 41.82, 42.07, 42.55, 43.04, 43.53, 44.01, 44.50, 44.74, 45.23, 45.72, 46.20, 46.69, 47.18, 47.42, 47.91, 48.39, 48.88, 49.36, 49.85, 50.09, 50.58, 51.07, 51.55, 52.04, 52.53, 52.77, 53.26, 53.74, 54.23, 54.72, 55.20, 55.69], "cod": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 8.78, 8.88, 9.17, 9.49, 9.58, 9.85, 9.92, 10.18, 10.24, 10.54, 10.60, 10.83, 11.05, 11.09, 11.30, 11.40, 11.60, 11.62, 11.81, 11.98, 11.99, 12.23, 12.23, 12.38, 12.38, 12.51, 12.50, 12.62, 12.82, 12.79, 12.90, 12.86, 12.95, 12.90, 13.07, 13.01, 13.08, 13.14, 13.06, 13.11, 13.13, 13.16, 13.07, 13.09, 13.11, 13.00, 13.11, 13.00, 12.99, 12.86, 12.84, 12.70, 12.79, 12.74, 12.59, 12.54, 12.38, 12.31, 12.27, 12.19, 12.10, 11.92, 11.82, 11.62, 11.65, 11.45, 11.32, 11.11, 10.97, 10.82, 10.75, 10.59, 10.35, 10.18, 9.94, 9.75, 9.56], "shrimp": [58.61, 58.37, 57.88, 57.40, 56.91, 56.42, 55.94, 55.69, 55.21, 54.72, 54.23, 53.75, 53.26, 53.02, 52.53, 52.04, 51.56, 51.07, 50.59, 50.34, 49.86, 49.37, 40.10, 39.51, 38.74, 38.17, 37.60, 36.84, 36.28, 35.54, 34.98, 34.45, 33.90, 33.18, 32.48, 31.95, 31.25, 30.91, 30.23, 29.71, 29.04, 28.38, 27.89, 27.41, 26.92, 26.28, 25.80, 25.18, 24.71, 24.10, 23.65, 23.20, 22.61, 22.16, 21.58, 21.14, 20.73, 20.30, 19.75, 19.20, 18.79, 18.26, 17.99, 17.47, 17.08, 16.57, 16.07, 15.69, 15.34, 14.96, 14.49, 14.13, 13.66, 13.31, 12.99, 12.54, 12.21, 11.78, 11.45, 11.03, 10.83, 10.42, 10.02, 9.72, 9.34, 9.04, 8.77, 8.49, 8.13, 7.85, 7.50, 7.17, 7.00, 6.67, 6.42, 6.11, 5.86, 5.56, 5.27]}'

local fishchances = mw.text.jsonDecode(js)

local helper = require('Module:Chart data')

local palette = "spring_pastels"
local colors = {
	tostring(helper.colorPalettes[palette][1]:fade(0.2)),
	tostring(helper.colorPalettes[palette][1]),
	tostring(helper.colorPalettes[palette][2]:fade(0.2)),
	tostring(helper.colorPalettes[palette][2]),
	tostring(helper.colorPalettes[palette][3]:fade(0.2)),
	tostring(helper.colorPalettes[palette][3]),
	tostring(helper.colorPalettes[palette][4]:fade(0.2)),
	tostring(helper.colorPalettes[palette][4])
}

local data = {
	type = 'scatter',
	data = {
		datasets = {
			{
				label = 'Bass',
				showLine = true,
				fill = false,
				pointStyleImg='Raw bass.png',
				pointRadius=0,
				backgroundColor = colors[1],
				borderColor = colors[2],
				data = helper.convertToXYFormat(fishchances.bass)
			},
			{
				label = 'Mackerel',
				showLine = true,
				fill = false,
				pointStyleImg='Raw mackerel.png',
				pointRadius=0,
				backgroundColor = colors[5],
				borderColor = colors[6],
				data = helper.convertToXYFormat(fishchances.mackerel)
			},
			{
				label = 'Cod',
				showLine = true,
				fill = false,
				pointStyleImg='Raw cod.png',
				pointRadius=0,
				backgroundColor = colors[3],
				borderColor = colors[4],
				data = helper.convertToXYFormat(fishchances.cod)
			},
			{
				label = 'Shrimp',
				showLine = true,
				fill = false,
				pointStyleImg='Raw shrimps.png',
				pointRadius=0,
				backgroundColor = colors[7],
				borderColor = colors[8],
				data = helper.convertToXYFormat(fishchances.shrimp)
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
				scaleLabel = {
					display = true,
					labelString = 'Fishing Level'
				}
			},
			y = {
				scaleLabel = {
					display = true,
					labelString = 'Avg. fish per 100 scrolls'
				}
			}
		}
	}
}

return data