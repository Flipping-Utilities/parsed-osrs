local yesno = require('Module:Yesno')
local p = {}

local function colourPartToLumPart(part)
	part = (part/255)
	if (part < 0.03928) then
		part = part / 12.92
	else
		part = ((part + 0.055)/1.055)^2.4
	end
	return part
end

local function coloursToLum(r, g, b)
	r = colourPartToLumPart(r)
	g = colourPartToLumPart(g)
	b = colourPartToLumPart(b)

	return (r * 0.2126) + (g * 0.7152) + (b * 0.0722) + 0.05
end

function p.parseColor(col)
	local r, g, b = col:match('#([0-9a-fA-F][0-9a-fA-F])([0-9a-fA-F][0-9a-fA-F])([0-9a-fA-F][0-9a-fA-F])')
	if r ~= nil then
		r = tonumber(r, 16)
		g = tonumber(g, 16)
		b = tonumber(b, 16)
	else
		r,g,b = col:match('#([0-9a-fA-F])([0-9a-fA-F])([0-9a-fA-F])')
		if r ~= nil then
			r = tonumber(r .. r, 16)
			g = tonumber(g .. g, 16)
			b = tonumber(b .. b, 16)
		else
			return nil
		end
	end

	if r == nil then
		return ''
	end

	local lum = coloursToLum(r,g,b)

	--RGB values of light and dark theme respectively
	local rl, gl, bl, rd, gd, bd = 251, 251, 251, 23, 33, 54

	local luml = coloursToLum(rl, gl, bl)
	local lumd = coloursToLum(rd, gd, bd)
	
	local ratiol = luml / lum
	if lum > luml then
		ratiol = 1 / ratiol
	end

	local ratiod = lumd / lum
	if lum > lumd then
		ratiod = 1 / ratiod
	end

	if ratiol < 3 then
		return 'rs-title-bg-on-light'
	end

	if ratiod < 3 then
		return 'rs-title-bg-on-dark'
	end

	return ''
end

function p.main(frame)
	local args = frame:getParent().args
	local text = args.t or args[2]
	local color = args.c or args[1] or 'black'
	
	local bgclass = p.parseColor(color)

	return p._main(text, color, bgclass)
end

function p._main(text, color, bgclass)
	local ret = mw.html.create('span')
		:wikitext(text)
		:css('color', color)
		:addClass(bgclass)

	return ret
end
	
return p