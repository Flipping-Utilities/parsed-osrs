local chart = require('Module:Chart data')
local points = {
  [false] = { --trapper=false
  	--yaktwee
    [false] = {{ x=72, y=1.1647 }, { x=73, y=1.1780 }, { x=74, y=1.1897 }, { x=75, y=1.1994 }, { x=76, y=1.2128 }, { x=77, y=1.2247 }, { x=78, y=1.2459 }, { x=79, y=1.2567 }, { x=80, y=1.2719 }, { x=81, y=1.2846 }, { x=82, y=1.3005 }, { x=83, y=1.3131 }, { x=84, y=1.3305 }, { x=85, y=1.3418 }, { x=86, y=1.3608 }, { x=87, y=1.3710 }, { x=88, y=1.3839 }, { x=89, y=1.4085 }, { x=90, y=1.4215 }, { x=91, y=1.4415 }, { x=92, y=1.4533 }, { x=93, y=1.4721 }, { x=94, y=1.4874 }, { x=95, y=1.5059 }, { x=96, y=1.5208 }, { x=97, y=1.5383 }, { x=98, y=1.5556 }, { x=99, y=1.5734 }},
    [true] = {{ x=72, y=1.3615 }, { x=73, y=1.3754 }, { x=74, y=1.3840 }, { x=75, y=1.3939 }, { x=76, y=1.4081 }, { x=77, y=1.4187 }, { x=78, y=1.4380 }, { x=79, y=1.4483 }, { x=80, y=1.4641 }, { x=81, y=1.4744 }, { x=82, y=1.4896 }, { x=83, y=1.5017 }, { x=84, y=1.5186 }, { x=85, y=1.5299 }, { x=86, y=1.5460 }, { x=87, y=1.5568 }, { x=88, y=1.5690 }, { x=89, y=1.5904 }, { x=90, y=1.6021 }, { x=91, y=1.6207 }, { x=92, y=1.6323 }, { x=93, y=1.6503 }, { x=94, y=1.6633 }, { x=95, y=1.6810 }, { x=96, y=1.6930 }, { x=97, y=1.7108 }, { x=98, y=1.7248 }, { x=99, y=1.7436 }},
  },
  [true] = {--trapper=true
  	--yaktwee
    [false] = {{ x=72, y=1.2135 }, { x=73, y=1.2278 }, { x=74, y=1.2383 }, { x=75, y=1.2476 }, { x=76, y=1.2639 }, { x=77, y=1.2728 }, { x=78, y=1.2934 }, { x=79, y=1.3054 }, { x=80, y=1.3205 }, { x=81, y=1.3325 }, { x=82, y=1.3476 }, { x=83, y=1.3594 }, { x=84, y=1.3768 }, { x=85, y=1.3884 }, { x=86, y=1.4064 }, { x=87, y=1.4190 }, { x=88, y=1.4305 }, { x=89, y=1.4544 }, { x=90, y=1.4667 }, { x=91, y=1.4842 }, { x=92, y=1.4980 }, { x=93, y=1.5170 }, { x=94, y=1.5303 }, { x=95, y=1.5505 }, { x=96, y=1.5626 }, { x=97, y=1.5826 }, { x=98, y=1.5978 }, { x=99, y=1.6161 }},
    [true] = {{ x=72, y=1.4092 }, { x=73, y=1.4217 }, { x=74, y=1.4331 }, { x=75, y=1.4411 }, { x=76, y=1.4553 }, { x=77, y=1.4650 }, { x=78, y=1.4846 }, { x=79, y=1.4959 }, { x=80, y=1.5097 }, { x=81, y=1.5206 }, { x=82, y=1.5349 }, { x=83, y=1.5473 }, { x=84, y=1.5626 }, { x=85, y=1.5730 }, { x=86, y=1.5894 }, { x=87, y=1.6008 }, { x=88, y=1.6131 }, { x=89, y=1.6342 }, { x=90, y=1.6456 }, { x=91, y=1.6622 }, { x=92, y=1.6753 }, { x=93, y=1.6926 }, { x=94, y=1.7047 }, { x=95, y=1.7217 }, { x=96, y=1.7343 }, { x=97, y=1.7525 }, { x=98, y=1.7658 }, { x=99, y=1.7838 }},
  },
}


local p = {}
function p.main()
    local plot = chart.newChart { type = 'scatter' }
        :setTitle('Average charm sprites per lure')
        :setDimensions('540px', '400px', '300px', '300px', true)
        :setOptions{
			maintainAspectRatio = false,
			colorPalette = chart.colorPalettes.qualitative,
			tooltips = {
				format = 'harvestLives',
				mode = 'nearest',
				axis = 'x',
				intersect = false
			}
		}
        :setXLabel('Hunter level')
        :setXLimits(nil, nil, 1)
        :setYLabel('Average charm sprite spawned')
	    :setYLimits(nil, nil, 10)

	
	plot:newDataSet({
		label="No boosts",
		showLine=true,
		fill=false,
		data=points[false][false],
		pointStyleImg='Sprite lure.png',
		color='blue'
	})
	plot:newDataSet({
		label="With trapper outfit",
		showLine=true,
		fill=false,
		data=points[true][false],
		pointStyleImg='Volcanic trapper head.png',
		color='darkred'
	})
	plot:newDataSet({
		label="With enhanced yaktwee stick",
		showLine=true,
		fill=false,
		data=points[false][true],
		pointStyleImg='Enhanced yaktwee stick.png',
		color='darkgoldenrod'
	})
	plot:newDataSet({
		label="With both outfit and stick",
		showLine=true,
		fill=false,
		data=points[true][true],
		pointStyleImg='Hunter.png',
		color='darkgreen'
	})

    return plot

end
return p