--------------------------
-- Module for [[Template:Infobox Media]]
--------------------------
local p = {}

-- "imports"
local onmain = require('Module:Mainonly').on_main
local yesno = require('Module:Yesno')
local paramtest = require('Module:Paramtest')
local infobox = require('Module:Infobox')
local cleanimg = require('Module:Clean image').clean

local media_type = {
	video = { text = '[[Video]]', category = 'Videos' },
	stream = { text = '[[Livestream]]', category = 'Livestreams' },
	podcast = { text = '[[Podcast]]', category = 'Podcasts' }
}

function p.main(frame)
	local args = frame:getParent().args
	local ret = infobox.new(args)

	ret:defineParams{
		{ name = 'name', func = 'name' },
		{ name = 'image', func = imgarg },
		{ name = 'uploader', func = 'has_content' },
		{ name = 'date', func = 'has_content' },
		{ name = 'type', func = 'has_content' },
		{ name = 'type_link',  func = { name = lookuparg, params = { media_type, 'type', 'text' }, flag = { 'r', 'd', 'r' } } },
		{ name = 'category', func = 'has_content' },
		{ name = 'subject', func = 'has_content' },
		{ name = 'participants', func = 'has_content' },
		{ name = 'duration', func = 'has_content' },
		{ name = 'youtube', func = 'has_content' },
		{ name = 'youtube_link', func = { name = youtube, params = { 'youtube' }, flag = 'd' } },
		{ name = 'twitch', func = 'has_content' },
		{ name = 'twitch_link', func = { name = twitch, params = { 'twitch' }, flag = 'd' } },
		{ name = 'facebook', func = 'has_content' },
		{ name = 'facebook_link', func = { name = facebook, params = { 'facebook' }, flag = 'd' } },
		{ name = 'file', func = { name = file, params = { 'file' }, flag = 'd' } },
		{ name = 'bucketarg', func = { name = bucketarg, params = {
				'name', 'image', 'date', 'type', 'category', 'subject', 'participants', 'duration', 'twitch', 'youtube', 'facebook', 'file'
			}, flag = 'd' } }
	}

	ret:useBucket('media', {
		bucketarg = 'json'
	})

	ret:setMaxButtons(4)	
	ret:create()
	ret:cleanParams()
	ret:customButtonPlacement(true)
	
	ret:defineLinks()

	ret:defineName('Infobox Media')
	ret:addClass('infobox-media')

	ret:addButtonsCaption()

	-- PARAMETER: name
	ret:addRow{
		{ tag = 'argh', content = 'name', class='infobox-header', colspan = '20' }
	}

	-- PARAMETER: image
	if args['type'] and (string.lower(args['type']) == 'video' or string.lower(args['type']) == 'stream') then
		ret:addRow{
			{ tag = 'argd', content = 'image', class = 'infobox-image infobox-full-width-content', colspan = '20' }
		}
	end

	-- PARAMETER: uploader
	ret:pad(20)
	ret:addRow{
		{ tag = 'th', content = 'Uploader', colspan = '8' },
		{ tag = 'argd', content = 'uploader', colspan = '12' }
	}
	
	-- PARAMETER: date
	ret:addRow{
		{ tag = 'th', content = 'Publish date', colspan = '8' },
		{ tag = 'argd', content = 'date', colspan = '12' }
	}
	
	-- PARAMETER: type
	ret:addRow{
		{ tag = 'th', content = 'Type', colspan = '8' },
		{ tag = 'argd', content = 'type_link', colspan = '12' }
	}
	:pad(20)
	
	ret:addRow{
		{ tag = 'th', content = 'Details', class='infobox-subheader', colspan = '20' }
	}
	:pad(20)

	-- PARAMETER: category
	ret:addRow{
		{ tag = 'th', content = 'Category', colspan = '8' },
		{ tag = 'argd', content = 'category', colspan = '12' }
	}

	-- PARAMETER: subject
	ret:addRow{
		{ tag = 'th', content = 'Subject', colspan = '8' },
		{ tag = 'argd', content = 'subject', colspan = '12' }
	}
	
	-- PARAMETER: participants
	if not ret:paramGrep('participants','no') then
		ret:addRow{
			{ tag = 'th', content = 'Participants', colspan = '8' },
			{ tag = 'argd', content = 'participants', colspan = '12' }
		}
	end
	
	-- PARAMETER: duration
	ret:addRow{
		{ tag = 'th', content = 'Duration', colspan = '8' },
		{ tag = 'argd', content = 'duration', colspan = '12' }
	}
	:pad(20)
	
	ret:addRow{
		{ tag = 'th', content = 'Media', class='infobox-subheader', colspan = '20' }
	}
	:pad(20)

	-- PARAMETER: youtube
	if ret:paramDefined('youtube') then
		ret:addRow{
			{ tag = 'argd', content = 'youtube_link', class = 'infobox-full-width-content', colspan = '20' }
		}
	end
	
	-- PARAMETER: twitch
	if ret:paramDefined('twitch') then
		ret:addRow{
			{ tag = 'argd', content = 'twitch_link', class = 'infobox-full-width-content', colspan = '20' }
		}
	end
	
	-- PARAMETER: facebook
	if ret:paramDefined('facebook') then
		ret:addRow{
			{ tag = 'argd', content = 'facebook_link', class = 'infobox-full-width-content', colspan = '20' }
		}
	end
	ret:pad(20)
	
	-- PARAMETER: file
	if ret:paramDefined('file') then
		ret:addRow{
			{ tag = 'argd', content = 'file', class = 'infobox-image infobox-full-width-content', colspan = '20',
				css = { ['padding'] = '3px 0 0.2em 0',
						['border-right'] = '0'
					}
			}
		}
	end

	ret:finish()
	if onmain() then
		local a1 = ret:param('all')
		local a2 = ret:categoryData()
		ret:wikitext(addcategories(a1, a2))
	end
	return ret:tostring()
end

function imgarg(arg)
	if infobox.isDefined(arg) then
		return cleanimg{ file = arg, width = 300, height = 300 }
	end
	return nil
end

function name(arg)
	return string.match(arg or '','%S') and arg or nil
end

function lookuparg(t, c, y)
	local arg = t[string.lower(c or '')]
	if arg then
		if y ~= nil and y ~= '' then
			return arg[y]
		else
			return arg
		end
	end
	return nil
end

function youtube(arg)
	if infobox.isDefined(arg) then
		return '[[File:YouTube small logo.png|15px|link=]] ['..arg..' Watch on YouTube]'
	end
	return nil
end

function twitch(arg)
	if infobox.isDefined(arg) then
		return '[[File:Twitch small logo.png|15px|link=]] ['..arg..' Watch on Twitch]'
	end
	return nil
end

function facebook(arg)
	if infobox.isDefined(arg) then
		return '[[File:Facebook-logo-Update-Hints.png|15px|link=]] ['..arg..' Watch on Facebook]'
	end
	return nil
end

function file(arg)
	if string.match(arg, "%.ogg$") or string.match(arg, "%.mp3$") then
		frame = mw.getCurrentFrame()
		return frame:expandTemplate{ title = 'Listen inline', args = { filename = arg } }
	end
end

-- bucket JSON
function bucketarg(name, image, publish_date, media_type, category, subject, participants, duration, twitch, youtube, facebook, file)
	local toJSON = {
		name = name,
		image = image,
		['date'] = publish_date,
		['type'] = string.lower(tostring(media_type) or ''),
		category = category,
		subject = subject,
		participants = participants,
		duration = string.lower(tostring(duration) or ''),
		twitch = twitch,
		youtube = youtube,
		facebook = facebook,
		file = file
	}

	for k,v in pairs(toJSON) do
		if v == '' or (type(v) == 'string' and string.find(v,'action=edit')) then
			toJSON[k] = nil
		else
			toJSON[k] = mw.text.unstrip(v)
		end
	end

	return mw.text.jsonEncode(toJSON)
end

function addcategories(args, catargs)
	local ret = {}
	
	local cat_map = {
		-- Added if the parameter has content
		defined = {

		},
		-- Added if the parameter has no content
		notdefined = {
			uploader = 'Needs media uploader',
			['date'] = 'Needs media upload date',
			['type'] = 'Needs media type',
			category = 'Needs media category',
			subject = 'Needs media subject',
			duration = 'Needs media duration',
			participants = 'Needs media participants'
		},
		podcastnotdefined = {
			file = 'Needs media file'
		},
	}
	
	-- Run and add mapped categories
	for n, v in pairs(cat_map.defined) do
		if catargs[n] and catargs[n].one_defined then
			table.insert(ret,v)
		end
	end
	for n, v in pairs(cat_map.notdefined) do
		if catargs[n] and catargs[n].all_defined == false then
			table.insert(ret,v)
		end
	end
	
	-- Add the associated media type if matched
	if args['type'] then
		local category = lookuparg(media_type, args['type'].d, 'category' )
		if category then
			table.insert(ret, category)
		else
			table.insert(ret, 'Needs media type')
		end
	end
	
	if args['category'] then
		local cat = string.lower(args['category'].d):gsub("%[", ""):gsub("%]", "")
		if cat == 'trailer' then
			table.insert(ret, 'Trailers')
		elseif cat == 'behind the scenes' or cat == 'month ahead' then
			table.insert(ret, 'Behind the Scenes')
		elseif cat == 'pollcast' then
			table.insert(ret, 'Pollcast')
		elseif cat == 'above the lore' then
			table.insert(ret, 'Above the Lore')
		end
	end
	
	-- Podcast specific
	if args['type'].d:lower() == 'podcast' then
		for n, v in pairs(cat_map.podcastnotdefined) do
			if catargs[n] and catargs[n].all_defined == false then
				table.insert(ret,v)
			end
		end
	end
	
	-- combine table and format category wikicode
	for i, v in ipairs(ret) do
		if (v ~= '') then
			ret[i] = string.format('[[Category:%s]]', v)
		end
	end

	return table.concat(ret, '')
end

return p