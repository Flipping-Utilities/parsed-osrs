local p = {}
local yesno = require('Module:Yesno')

local MAX_WIDTH = 150
local MAX_STAGES = 14
local STAGE = 'stage'
local WATERED = 'watered'
local DISEASED = 'diseased'
local DEAD = 'dead'

--
-- Checks if the args parameter contains the given parm name
--
-- @param args {table} Module input arguments
-- @param paramName {string} Name of the parameter
-- @return {boolean} True if the given entry exists
--
local function hasEntry(args, paramName)
	for i = 1, MAX_STAGES do
		if args[paramName..i] then
			return true
		end
	end
	return false
end

--
-- Adds a new entry to the given table row
--
-- @param tr {table-row} Table row to add element to
-- @param image_info {object} FileInfo object that contains information about the file to add
-- @param width {integer} The width of the file (image)
--
local function addEntry(tr, imageData)
	if imageData then
		tr:tag('td'):addClass('growth-stage'):wikitext(imageData)
	else
		tr:tag('td'):addClass('table-na'):wikitext('N/A')
	end
end

--
-- Returns nil is the imageName is nil or empty
--
-- @param imageName {string} full path of the image
-- @return {string} nil if the imageName param is nil or empty, else imageName
--
local function parseImageName(imageName)
	if not string.find(imageName or '', '%S') then
		return nil
	end

	return imageName
end

--
-- Parses the args table and returns a table of FileInfo objects representing the parsed data
--
-- @param args {table} Represents the entry arguments passed to this module
-- @return {table} Returns a table of FileInfo objects
--
local function gatherImages(args)
	local images = {}
	for i = 1, MAX_STAGES do
		images[#images + 1] = {
			healthy =	parseImageName(args[STAGE..i]),
			watered =	parseImageName(args[WATERED..i]),
			diseased =	parseImageName(args[DISEASED..i]),
			dead =		parseImageName(args[DEAD..i]),
		}
	end
	
	return images
end

function p._main(args)
	local hasWatered = hasEntry(args, WATERED)
	local hasDiseased = hasEntry(args, DISEASED)
	local hasDead = hasEntry(args, DEAD)

	local tbl = mw.html.create('table')
		:addClass('wikitable growth-stage-table')
		:css('text-align','center')
	local header = tbl:tag('tr')
	header:tag('th'):wikitext('Stage')
	header:tag('th'):wikitext('Healthy')
	if hasWatered then
		header:tag('th'):wikitext('Watered')
	end
	if hasDiseased then
		header:tag('th'):wikitext('Diseased')
	end
	if hasDead then
		header:tag('th'):wikitext('Dead')
	end

	local images = gatherImages(args)

	for i = 1, MAX_STAGES do
		local img = images[i]
		local hasStage = img.healthy or img.watered or img.diseased or img.dead

		if hasStage then
			local tr = tbl:tag('tr')
			tr:tag('td'):wikitext(i)

			addEntry(tr, img.healthy)
			
			if hasWatered then
				addEntry(tr, img.watered)
			end
			if hasDiseased then
				addEntry(tr, img.diseased)
			end
			if hasDead then
				addEntry(tr, img.dead)
			end
		end
	end

	return tbl
end

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

return p