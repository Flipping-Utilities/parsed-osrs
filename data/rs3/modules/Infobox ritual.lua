--{{d|unused and superseded}}
--<nowiki>

--[=[<pre>
-- Implements [[Template: Infobox ritual]]
--]=]
local p = {}

--please don't fiddle with this without at least trying to talk to me (waitingtocompile)
--this is an incomplete module, not yet ready for actual use

local yesno = require('Module:Yesno')
local params = require('Module:Paramtest')
local skillpic = require('Module:Skill clickpic')._main
local editbutton = require('Module:Edit button')

--if this needs to be raised, the table formatting will need to be revisited
local maxglyphs = 3
--this can be raised safely, all it will do is make the editbox clunkier to read, currently it's set to the maximum found in game
local maxfocusoptions = 10

--currently in game a max of three kinds of core glyph, and up to ten kinds of focus.

local necroimg = '[[File:Necromancy-icon.png|21x21px|link=Necromancy|alt=Necromancy]]'

function p.main(frame)
	local args = frame:getParent().args
	
	local function glyph_list()
		local retlist = {}
		
		return retlist
	end
	
	local function focus_list()
		local retlist = {}
		
		return retlist
	end
	
	local ritualname,
		level,
		experience,
		tier,
		durability,
		lightsources,
		ectoplasm,
		quest = params.defaults{
			{args.name, mw.title.getCurrentTitle().text},
			{args.level, editbutton('?')},
			{args.xp, editbutton('?')},
			{args.tier, editbutton('?')},
			{args.durability, 1},
			{args.lightsources, editbutton('?')},
			{args.ectoplasm, editbutton('?')},
			{args.quest, nil}
		}
	
	local members = yesno(args.members)
	
	local glyphs = {}
	for i=1,maxglyphs,1 do
		local glyph = args['glyph'..i]
		if glyph then
			local img = params.default_to(args['glyps'..i..'img'], glyph..'.png'):gsub('File:', '')
			local count = params.default_to(args['glyph'..i..'count'], '1')
			table.insert(glyphs, {name = '[['..glyph..']]', img = string.format('[[File:%s||21px|link=%s]]', img, glyph), count = count})
		end
	end
	
	local focusoptions = {}
	for i=1,maxfocusoptions,1 do
			local inputitem = args['focusinput'..i]
			local outputitem = args['focusoutput'..i]
			if inputitem and outputitem then
				local inputcount = params.default_to(args['focusinput'..i..'count'], '1')
				local inputimg = params.default_to(args['focusinput'..i..'img'], inputitem..'.png'):gsub('File:', '')
				local outputcount = params.default_to(args['focusoutput'..i..'count'], '1')
				local outputimg = params.default_to(args['focusoutput'..i..'img'], outputitem..'.png'):gsub('File:', '')
				table.insert(focusoptions, {
					inputitem = '[['..inputitem..']]', inputcount = inputcount, inputimg = string.format('[[File:%s|link=%s]]', inputimg, inputitem),
					outputitem = '[['..outputitem..']]', outputcount = outputcount, outputimg = string.format('[[File:%s|link=%s]]', outputimg, outputitem)})
			end
		end
	
	return p._main(frame, ritualname, level, experience, tier, durability, lightsources, ectoplasm, members, quest, glyphs, focusoptions)
end


function p._main(frame, ritualname, level, experience, tier, durability, lightsources, ectoplasm, members, quest, glyphs, focusoptions)
	local ret = mw.html.create('table')
	ret :addClass('wikitable')
		:css({width = '50%',
			['max-width'] = '500px'})
		
	ret:tag('caption'):wikitext(ritualname)
	
	ret :tag('tr')
		:css('text-align', 'center')
		:tag('th')
			:css('width', '25%')
			:wikitext(necroimg..' Level')
			:done()
		:tag('th')
			:css('width', '25%')
			:wikitext(necroimg..' XP')
			:done()
		:tag('th')
			:css('width', '25%')
			:wikitext('Tier')
			:done()
		:tag('th')
			:css('width', '25%')
			:wikitext('Durability')
			:done()
		:done()
	
	ret :tag('tr')
		:css('text-align', 'center')
		:tag('td'):wikitext(level):done()
		:tag('td'):wikitext(experience):done()
		:tag('td'):wikitext(tier):done()
		:tag('td'):wikitext(durability):done()
		:done()
	
	ret:tag('tr'):tag('th'):attr('colspan', '4'):wikitext('Requirements'):done()
	
	local memberstemplate = members and '[[File:P2P icon.png|21px|link=]] Members only' or '[[File:F2P icon.png|21px|link=]] Free-to-play'
	
	ret :tag('tr')
		:tag('td')
			:attr('colspan', '4')
			:wikitext(memberstemplate)
			:done()
		:done()
	
	--if there are any special requirements (currently this is just quests)
	if quest then
		ret:tag('tr')
			:tag('td')
				:attr('colspan', '4')
				:wikitext(skillpic('quest')..' '..quest)
				:done()
			:done()
	end
	
	ret:tag('tr'):tag('th'):attr('colspan', '4'):wikitext('Inputs'):done()
	
	local coreinputkinds = ret:tag('tr'):css('text-align', 'center')
	--TODO: add some kind of wikilink to candles in general, also maybe an icon for indicating candles?
	coreinputkinds:tag('th')
		:wikitext('Light Sources')
		:done()
	
	--TODO: check that this actually formats nicely, add a sanity check for too many glyphs, and possibly an infil for unnused glyph slots
	for _,glyph in ipairs(glyphs) do
		coreinputkinds:tag('th')
			:wikitext(glyph.img..' '..glyph.name)
			:done()
	end
	coreinputkinds:done()
	
	local coreinputcounts = ret:tag('tr'):css('text-align', 'center')
	
	coreinputcounts:tag('td'):wikitext(lightsources):done()
	
	--TODO: check that this actually formats nicely, add a sanity check for too many glyphs, and possibly an infil for unnused glyph slots
	for _,glyph in ipairs(glyphs) do
		coreinputcounts:tag('td'):wikitext(glyph.count):done()
	end
	
	ret :tag('tr')
		:css('text-align', 'center')
		:tag('th')
			:attr('colspan', '2')
			:wikitext('Outputs')
			:done()
		:tag('td')
			:attr('colspan', '2')
			:wikitext(ectoplasm..'[[File:Ectoplasm.png|link=Ectoplasm]][[Ectoplasm]]')
			:done()
		:done()
	
	ret :tag('tr')
		:tag('th')
			:attr('colspan', '2')
			:wikitext('Focus')
			:done()
		:tag('th')
			:attr('colspan', '2')
			:wikitext('Output')
			:done()
		:done()
	
	for _,focus in ipairs(focusoptions) do
		ret :tag('tr')
			:tag('td')
				:attr('colspan', '2')
				:wikitext(focus.inputcount..' '..focus.inputimg..' '..focus.inputitem)
				:done()
			:tag('td')
				:attr('colspan', '2')
				:wikitext(focus.outputcount..' '..focus.outputimg..' '..focus.outputitem)
				:done()
			:done()
	end
	
	return tostring(ret)
end

return p