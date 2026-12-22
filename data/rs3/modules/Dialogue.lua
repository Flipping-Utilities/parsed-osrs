local p = {}

function p.invoke_main(frame)
	local args = frame:getParent().args
	return p.main(args)
end

function p.main(args)
	local dtype = string.lower( args[1] or '' )
	local pagetitle = mw.title.getCurrentTitle()
	local pagename = pagetitle.text
	local basepagename = pagetitle.baseText
	local ns120 = pagetitle.namespace == 120  -- Transcript namespace
	local linkarg = args.link
	local link = '[[' .. ( linkarg or pagename ) .. ']]'
	local linkb = args.linkb
	local linkband = linkb and ( '[[' .. linkb .. ']] and ' ) or ''
	local title = args.title or pagename
	local displaynumber = dtype == 'museumdisplay' and string.gsub(pagename,'[^%d]', '') or ''
	
	if dtype == 'update' then
		link = string.format('[[Update:%s|%s]]', ( linkarg or pagename ):gsub('^Update:', ''), pagename)
	end
	
	local sentences = {
		['ability'] = 'the transcript related to ' .. linkband .. 'the ability ' .. link,
		['achievement'] = 'the transcript related to ' .. linkband .. 'the achievement ' .. link,
		['buff'] = 'the transcript related to ' .. linkband .. 'the status effect ' .. link,
		['case'] = 'the transcript related to the court case ' .. link,
		['casedocument'] = 'the transcript of the ' .. link .. ' related to the case [[' .. (linkb or '') .. ']]',
		['debuff'] = 'the transcript related to ' .. linkband .. 'the status effect ' .. link,
		['dgjournal'] = 'the transcript of ' .. linkband .. link,
		['glyph'] = 'the transcript related to ' .. linkband .. 'the Necromancy glyph ' .. link,
		['irl'] = 'the transcript related to ' .. linkband .. link,
		['item'] = 'the transcript of ' .. linkband .. link,
		['museumdisplay'] = 'the transcript of [[Varrock Museum displays#Display ' .. displaynumber .. '|Varrock Museum display No. ' .. displaynumber .. ']]',
		['mystery'] = 'the transcript related to the Archaeology mystery ' .. link,
		['perk'] = 'the transcript related to ' .. linkband .. 'the Invention perk ' .. link,
		['prayer'] = 'the transcript related to ' .. linkband .. 'the prayer ' .. link,
		['questjournal'] = 'the transcript related to ' .. linkband .. '[[' .. (linkarg or basepagename) .. ']]',
		['research'] = 'the transcript of the Archaeology [[research]] named ' .. link,
		['scenery'] = 'the transcript related to ' .. linkband .. 'the scenery object ' .. link,
		['spell'] = 'the transcript related to ' .. linkband .. 'the spell ' .. link,
		['status'] = 'the transcript related to ' .. linkband .. 'the status effect ' .. link,
		['th'] = 'the transcript of the [[Treasure Hunter]] promotion ' .. link,
		['tutorial'] = 'the transcript related to ' .. linkband .. 'the tutorial ' .. link,
		['video'] = 'the transcript related to ' .. linkband .. link,
		['voyage'] = 'the transcript related to ' .. linkband .. 'the voyage ' .. link,
		['update'] = 'the transcript related to ' .. linkband .. 'the update ' .. link
	}
	local defaultText = 'the transcript related to ' .. linkband .. link
	local source = 'The content below is copied verbatim from \'\'RuneScape\'\' and thus copyrighted by [[Jagex]].'
	if dtype == 'irl' then
		source = 'The content below has been transcribed from a real-life act by [[Jagex]].'
	end
	
	local startTable = '{| class="messagebox standard-talk plainlinks" style="border-left:none; text-align:center;"\n|-\n| '
	local line = 'This page contains ' .. ( sentences[dtype] or defaultText ) .. '.'
	local endTable = '<br clear="all" /><div style="font-size:0.85em; line-height:1.4em;">' .. source .. '</div>\n|-\n|}'
	
	local header = startTable .. line .. endTable
	
	local cats = {
		['ability'] = {'Ability transcripts'},
		['achievement'] = {'Achievement transcripts'},
		['buff'] = {'Status effect transcripts'},
		['case'] = {'Court case transcripts'},
		['casedocument'] = {'Court case transcripts', 'Item transcripts', 'Non-spoken transcripts'},
		['debuff'] = {'Status effect transcripts'},
		['dgjournal'] = {'Dungeoneering journal transcripts', 'Item transcripts', 'Non-spoken transcripts'},
		['event'] = {'Event transcripts'},
		['familiar'] = {'Familiar dialogue'},
		['glyph'] = {'Item transcripts', 'Scenery transcripts', 'Non-spoken transcripts'},
		['irl'] = {'Real-life transcripts'},
		['item'] = {'Item transcripts', 'Non-spoken transcripts'},
		['miniquest'] = {'Miniquest transcripts'},
		['museumdisplay'] = {'Scenery transcripts', 'Varrock Museum display transcripts', 'Non-spoken transcripts'},
		['music'] = {'Music transcripts', 'Non-spoken transcripts'},
		['mystery'] = {'Mystery transcripts', 'Achievement transcripts'},
		['npc'] = {'NPC dialogue'},
		['pet'] = {'Pet dialogue'},
		['perk'] = {'Perk transcripts', 'Non-spoken transcripts'},
		['prayer'] = {'Prayer transcripts'},
		['quest'] = {'Quest transcripts'},
		['questjournal'] = {'Quest journal transcripts', 'Non-spoken transcripts'},
		['relic'] = {'Archaeology transcripts'},
		['research'] = {'Research transcripts', 'Non-spoken transcripts'},
		['saga'] = {'Miniquest transcripts', 'Fremennik Saga transcripts'},
		['scenery'] = {'Scenery transcripts'},
		['spell'] = {'Spell transcripts'},
		['status'] = {'Status effect transcripts'},
		['th'] = {'Treasure Hunter transcripts'},
		['tutorial'] = {'Tutorial transcripts'},
		['video'] = {'Real-life transcripts'},
		['voyage'] = {'Voyage transcripts'},
		['update'] = {'Update transcripts'}
	}
	
	local setcat = ''
	local displayTitle = ''
	if ns120 then
		local cat = cats[dtype] or {'Miscellaneous transcripts'}
		setcat = '[[Category:' .. table.concat(cat, ']][[Category:') .. ']]'
		
		local titleTypeIds = {
			['familiar'] = 1,
			['npc'] = 1,
			['pet'] = 1,
			['item'] = 2,
			['miniquest'] = 2,
			['misc'] = 2,
			['quest'] = 2,
			['saga'] = 2,
			['questjournal'] = 3
		}
		local titleTypes = {
			'Dialogue for ' .. title,
			'Transcript of ' .. title,
			'Transcript of ' .. basepagename .. ' journal'
		}
		local newTitle = titleTypes[ titleTypeIds[dtype] or 2 ]
		displayTitle = mw.getCurrentFrame():callParserFunction{ name = 'DISPLAYTITLE', args = { newTitle } }
		-- set Transcript authors bucket
		if string.match(args.author or '', '%S') then
			local authors = {}
			for auth in string.gmatch(args.author, "[^;]+") do
				if string.lower(auth) == 'player' then
					table.insert(authors, 'Player character')
				else
					table.insert(authors, auth)
				end
			end
			bucket('transcript').put({author = authors, is_dialogue = false})
		end
	end
	
	return header .. setcat .. displayTitle
end

return p