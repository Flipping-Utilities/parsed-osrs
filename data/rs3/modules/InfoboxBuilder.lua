-- Helper module for converting portable infobox syntax to normal wikitext
-- @author User:Cook Me Plox

-- Defaults

local InfoboxBuilder = {}

local htmlmt = getmetatable(mw.html.create())
local htmlindex = htmlmt.__index

setmetatable(InfoboxBuilder, {
	-- Constructor for a new InfoboxBuilder object.
	__call = function(self)
				return mw.html.create('div'):addClass("infobox")
			 end,
	__index = htmlindex,
	__tostring = htmlmt.__tostring
})

-- Adds a title to the infobox object.
-- On meta wiki, titles are bolded
-- Expects an argument <value> of type wikitext-able
htmlindex.title = function(self, value)
	return self:tag('div'):addClass("infobox-title"):wikitext(value):done()
end

-- Adds a header to the infobox object.
-- On meta wiki, headers have background and are not bolded
-- Expects an argument <value> of type wikitext-able
htmlindex.header = function(self, value)
	local header = self
	header:tag('div'):addClass("infobox-header"):wikitext(value):done()
	header:padding()
	return header
end

htmlindex.subheader = function(self, value)
	local subheader = self
	subheader:padding()
	subheader:tag('div'):addClass("infobox-subheader"):wikitext(value):done()
	subheader:padding()
	return subheader
end

htmlindex.padding = function(self)
	return self:tag('div'):addClass("infobox-padding"):done()
end

-- Adds an image container with an image in it. Also applies a caption, if one exists.
-- Expects args of the form: {image = <image>, caption = <caption>} both of type wikitextable
htmlindex.image = function(self, args)
	local image = args.image
	local caption = args.caption
	local container = self:tag('div')
		:addClass('infobox-image-container')
		:tag('div')
		:addClass('infobox-image')
		:wikitext(image):done()
	if caption ~= nil then
		container:tag('div')
		:addClass('infobox-image-caption')
		:wikitext(caption):done()
	end
	return container:done()
end

-- Comma-separated icon size images 
htmlindex.image_icons = function(self, args)
	local images = mw.text.split(args.images, ", *")
	local caption = args.caption
	local container = self:tag('div')
		:addClass('infobox-image-container')
		for _, image in ipairs(images) do
			container:tag('div')
				:addClass('infobox-image.inventory-image'):wikitext(image):done()
		end
	if caption ~= nil then
		container:tag('div')
		:addClass('infobox-image-caption')
		:wikitext(caption):done()
	end
	return container:done()
end

-- Adds a group. Interpreting as a tabluar group
htmlindex._table = function(self)
	return self:tag('div'):addClass("infobox-table"):tag('div'):addClass("infobox-table-body")
end

htmlindex._end = function(self)
	return self:done():done()
end

-- Adds a row with optional label.
-- Expects args: {label = <label>?, value = <value>}
-- If value is nil, does not write a row
htmlindex.row = function(self, args)
	local label = args.label
	local value = args.value
	if value == nil or value == '' then
		return self
	end

	local row = self:tag('div'):addClass('infobox-table-row')
	if label ~= nil then
		row:tag('div'):addClass('infobox-table-row-label'):wikitext(label):done()
	end

	return row
		:tag('div'):addClass('infobox-table-row-value'):wikitext(value):done()
	:done()
end

htmlindex._group = function(self, hidden)
	if hidden then
		return self:tag('div'):addClass('infobox-group-hidden')
	end
	return self:tag('div'):addClass('infobox-group')
end

local Tabber = {}
Tabber.__index = Tabber
setmetatable(Tabber, {__index = htmlindex})

htmlindex.tabber = function(self)
	local obj = mw.html.create()
	obj.parent = self
	setmetatable(obj, Tabber)
	self:node(obj)
	return obj
end

function Tabber:_build(ret)
    local tabs = {}
    for _, tab in ipairs(self.nodes) do
        -- each node should be a tab
        table.insert(tabs, {name=tab.name, content=tostring(tab)})
    end
	table.insert(ret, require('Module:Tabber').main(tabs))
end

function Tabber:tab(name)
	local obj = self:tag('div'):addClass("infobox-tab")
	obj.name = name
	return obj
end

return InfoboxBuilder