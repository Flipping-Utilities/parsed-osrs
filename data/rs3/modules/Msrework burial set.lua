local p = {}

local lang = mw.getContentLanguage()

local data = {
	gear = {
		['full helm'] = {2, 'head armour'},
		['platelegs'] = {3, 'legwear'},
		['platebody'] = {5, 'body armour'},
		['armoured boots'] = {1, 'footwear'},
		['gauntlets'] = {1, 'hands armour'},
	},
	metals = {
		['adamant'] = {m='adamant', b='adamant bar', x=170, p=500, t=40, l=40, max=2, an=true, burial=true},
		['rune'] = {m='rune', b='rune bar', x=240, p=600, t=50, l=50, max=3, burial=true},
		['orikalkum'] = {m='orikalkum', b='orikalkum bar', x=350, p=700, t=60, l=60, max=3, an=true, burial=true},
		['necronium'] = {m='necronium', b='necronium bar', x=500, p=800, t=70, l=70, max=4, degrades=true, burial=true},
		['bane'] = {m='bane', b='bane bar', x=700, p=900, t=75, l=80, max=4, degrades=true, burial=true},
		['elder'] = {m='elder rune', b='elder rune bar', x=1000, p=1000, t=80, l=90, max=5, an=true, degrades=true, burial=true},
		['primal'] = {m='primal', b='primal bar', x=1400, p=1100, t=85, l=100, max=5, degrades=true, burial=true},
	},
	multipliers = {
		[0]=1, 0.8, 1, 1.2, 1.4, 1.6, burial = 0.5
	}
}

local numBarsBase = 12
data.metals['elder rune'] = data.metals.elder

function getTotalBars(metal_info)
	return numBarsBase * 2^(metal_info.max)
end

function makeBurialCraftingTable(metal_info, totalplusmult)
	return mw.getCurrentFrame():expandTemplate{ title = 'msrework burial set bars',
												args = {
													(metal_info.m:gsub("^%l", string.upper)),
													metal_info.max,
													metal_info.p,
													metal_info.x,
													totalplusmult,
													data.multipliers[metal_info.max]
												}
											}
end

function makeSetHeader(metal_info)
	return mw.getCurrentFrame():expandTemplate{ title = 'msrework burial set header', args = { metal_info.m, (metal_info.an and 'yes' or nil) } }
end

p.main = function(frame)
	return frame:preprocess(p._main(frame:getParent().args))
end
p._main = function(args)
	local ret = {}
	function append(...)
		for i,v in ipairs({...}) do
			table.insert(ret,v)
		end
	end
	local item = args[1]
	if not item then
		item = mw.title.getCurrentTitle().text
	end
	item = item:lower()
	local metal_info = data.metals[mw.text.split(item, ' ')[1]]
	local totalplusmult = 0
	for i=0,tonumber(metal_info.max),1 do
		totalplusmult = totalplusmult + data.multipliers[i]
	end
	append(makeSetHeader(metal_info))
	append('\n\n')
	append(makeBurialCraftingTable(metal_info, totalplusmult))
	return table.concat(ret, '')
end
-- p.main = function(args)
-- end

return p