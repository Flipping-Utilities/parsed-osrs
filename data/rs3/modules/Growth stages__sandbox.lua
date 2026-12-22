local p = {}
local ImageInfo = require("Module:ImageInfo")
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
--
function addEntry(pre, output, image_info)
	if image_info then
		table.insert(output, pre .. image_info:getRawImageLink())
	end
end

--
-- Gets the widest image in a set for the "Healthy" crop stages.
-- This assumes the "Healthy" stage always has the widest image file
--
-- @param images {table} A table containing a set of images representing crop growth stages
-- @return {integer} Returns the widest image in the "Healthy" crop stage set
--
local function get_largest_img(images)
	local largest = 0
	for i = 1, #images, 1
	do
		local size = 0
		if images[i].healthy then size = images[i].healthy:getWidth() end
		if size > largest then largest = size end
	end
	
	return largest
end

local function size_image(imagea, imageb, apply_relative_scale)
	if apply_relative_scale == true then
		ImageInfo._scaleToImage(imagea, imageb)
	else
		local width = imageb:getScaledWidth()
		ImageInfo._overrideWidth(imagea, width)
	end
end

--
-- Parses the args table and returns a table of FileInfo objects representing the parsed data
--
-- @param args {table} Represents the entry arguments passed to this module
-- @param scale_watered {boolean} True to auto-scale 'watered' images. EXPENSIVE CALL
-- @param scale_diseased {boolean} True to auto-scale 'diseased' images. EXPENSIVE CALL
-- @param scale_dead {boolean} True to auto-scale 'dead' images. EXPENSIVE CALL
-- @return {table} Returns a table of FileInfo objects
--
local function gather_images(args, scale_watered, scale_diseased, scale_dead)
	local images = {}
	for i = 1, MAX_STAGES do
		images[#images + 1] = {
			healthy =	ImageInfo:new(args[STAGE..i], true),
			watered =	ImageInfo:new(args[WATERED..i], scale_watered),
			diseased =	ImageInfo:new(args[DISEASED..i], scale_diseased),
			dead =		ImageInfo:new(args[DEAD..i], true),
		}
	end
	
	return images
end

--
-- Returns a value if not nil, or otherwise the default value
--
-- @param value {any} A value that maybe nil
-- @param default {any} The value that is returned if 'value' is nil
-- @return {any} Returns 'value' if not nil, otherwise 'default'
--
local function get_or_default(value, default)
	if value ~= nil then return value else	return default end
end

local function addToOutput(output, stages, stage)
	for i,v in ipairs(stages) do
		if string.find(v, stage) then
			table.insert(output, v)
		end
	end
end

function p._main(args)
	local hasWatered = hasEntry(args, WATERED)
	local hasDiseased = hasEntry(args, DISEASED)
	local hasDead = hasEntry(args, DEAD)
	local maxWidth = get_or_default(args['max_width'], MAX_WIDTH)

	local scaleWatered = get_or_default(yesno(args['relativescaling' .. WATERED]), true)
	local scaleDiseased = get_or_default(yesno(args['relativescaling' .. DISEASED]), false)
	local scaleDead = get_or_default(yesno(args['relativescaling' .. DEAD]), false)

	local output = {}
	local stages = {}
	table.insert(output, '{{Growth stages new')

	-- Collect file info: { file: object, name: string }
	local images = gather_images(args, scaleWatered, scaleDiseased, scaleDead)
	
	-- Find largest image in the set (by width)
	local largest = get_largest_img(images)

	for i = 1, MAX_STAGES do
		local img = images[i]
		local hasStage = img.healthy or img.watered or img.diseased or img.dead

		if hasStage then
			-- Apply scaling to the health images as a relation between the largest image
			-- and the maximum allowed width
			img.healthy:setScale(maxWidth / largest)
			addEntry('|stage' .. i .. ' = ', stages, img.healthy)
			
			if hasWatered then
				size_image(img.watered, img.healthy, scaleWatered)
				addEntry('|watered' .. i .. ' = ', stages, img.watered)
			end
			if hasDiseased then
				size_image(img.diseased, img.healthy, scaleDiseased)
				addEntry('|diseased' .. i .. ' = ', stages, img.diseased)
			end
			if hasDead then
				size_image(img.dead, img.healthy, scaleDead)
				addEntry('|dead' .. i .. ' = ', stages, img.dead)
			end
		end
	end
	
	addToOutput(output, stages, '|stage')
	addToOutput(output, stages, '|watered')
	addToOutput(output, stages, '|diseased')
	addToOutput(output, stages, '|dead')
	
	table.insert(output, '}}')

	local out = ''
	for i,v in ipairs(output) do
		out = out .. mw.text.nowiki(v) .. '\n'
	end
	
	return '<pre>' .. out .. '</pre>'
end

function p.main(frame)
	local args = frame:getParent().args
	return p._main(args)
end

return p