-- NOTE: THIS MODULE IS AN EXTENSION OF Module:Sandbox/User:Discograph/Infobox Monster Mechanics
-- BY /User:Discograph. I, /User:Pharros, DO NOT TAKE CREDIT FOR THE ORIGINAL MODULE'S FRAMEWORK.

-- NOTE: This module is a WIP prototype for a proposed monster stats layout that is meant to be
-- used separately from Module:Infobox Monster. It is not meant to be used as is, as it currently
-- still needs a lot of porting to be on par with an official module, and contains elements such as
-- a style switcher and monster info/image cards that should be removed from official module code.
-- In addition, the code could use some cleanup and refactoring still.

-- NOTE: This module can be tested by using the template
-- Template:Sandbox/User:Pharros/Infobox Monster as the preview page.

local p = {}
local html = mw.html
local infobox = require('Module:Infobox')
local inTabber = mw.getCurrentFrame():getParent():getTitle():match('^Tabber')

-- Edit button for unknown params
local editbutton = require('Module:Edit button')
local var = mw.ext.VariablesLua
local edit = editbutton("'''?''' (edit)")

local defaultStyle = 'NEW'
local selectedStyle = 'NEW'

local STYLES = {
	['NEW'] = {
		topTableStyle = {
			display = 'flex',
			--['flex-wrap'] = 'nowrap',
			['flex-wrap'] = 'wrap',
			['gap'] = '8px',
			['align-items'] = 'stretch',
			--['background-color'] = 'var(--body-dark)',
		},
		sharedSubheaderStyle = {
			['font-weight'] = 'bold',
			['font-size'] = '1em',
			['padding'] = '1px 3px',		
		},
		sharedPaddingStyle = {
			['height'] = '0.5em',
			['background-color'] = 'var(--body-main, #313e59)',	
		},
		sharedFieldStyle = {
			['flex'] = '1',
			['text-align'] = 'center',
			['border-inline'] = '1px solid var(--body-dark)',
			['background-color'] = 'var(--body-main, #313e59)',
			['padding'] = '2px 3px',
			--['margin-left'] = '-1px',
			['min-width'] = '0',
		},
		rowWrapStyle = {
    		display = 'flex',
    		['flex-direction'] = 'column',
    		['gap'] = '0',
    		['padding'] = '0',
    		['margin'] = '0.5em 0',
    		--['min-height'] = '60px',
    		--['background-color'] = 'var(--diff-context-background, #d0bd97)',	
		},
		sectionStyle = {
			display = 'flex',
			['flex-direction'] = 'column',
			['flex'] = '1 1 auto',
			['min-width'] = '240px',
			['max-width'] = '240px',
			['min-height'] = '360px',
			['height'] = 'auto',
			['border'] = '2px solid var(--body-border)',
		},
		textSectionStyle = {
			['border-collapse'] = 'collapse',
			['background-color'] = 'var(--body-main, #313e59)',
		},
		textSectionDataStyle = {
			display = 'flex',
			['flex-direction'] = 'column',
			--['border-inline'] = '2px solid var(--body-border)',
			['word-break'] = 'normal',
			['height'] = '100%',
		},
		gridSectionStyle = {
			['display'] = 'flex',
			['flex-direction'] = 'column',
			['justify-content'] = 'flex-start',
			['box-sizing'] = 'border-box',
			['background-color'] = 'var(--body-main, #313e59)',
		},
		cardStyle = {
			display = 'flex',
			['text-align'] = 'center',
			['flex-direction'] = 'column',
			['flex'] = '1',
			['min-height'] = '0',
			['height'] = '100%',
		},
		cardDataStyle = {
			display = 'flex',
			['flex'] = '1',
			['flex-direction'] = 'column',
		},
		nameStyle = {
			['font-size'] = '1.15em',
			['font-weight'] = 'bold',
			['line-height'] = 'normal',
			['text-align'] = 'center',
			['position'] = 'relative', 
			--['width'] = '100%',
			['min-height'] = '40px',
			--['margin-top'] = '0.25em',
		},
		combatLevelStyle = {
			['font-weight'] = 'normal',
			['padding'] = '0 20px',
			['margin-bottom'] = 'auto',
			['width'] = 'fit-content',
			['margin-inline'] = 'auto',
			['border'] = '2px solid var(--body-border)',
			['background-color'] = 'var(--body-main, #313e59)',
		},
	},
	['WIKI'] = {
		sharedFieldStyle = {
			['flex'] = '1',
			['text-align'] = 'center',
			['border-inline'] = '1px solid var(--body-border)',
			['background-color'] = 'var(--body-light), #d8ccb4)',
			['padding'] = '2px 3px',
			--['margin-left'] = '-1px',
			['min-width'] = '0',	
		},
	},
	['FANCY'] = {
		topTableStyle = {
			display = 'flex',
			--['flex-wrap'] = 'nowrap',
			['flex-wrap'] = 'wrap',
			['gap'] = '8px',
			['align-items'] = 'stretch',
			--['background-color'] = 'var(--body-dark)',
		},
		sharedSubheaderStyle = {
			['font-weight'] = 'bold',
			['font-size'] = '1em',
			['padding'] = '1px 3px',
			--['margin-top'] = '0.25em',
			--['margin'] = '0.25em 0 0.1em',
			--['margin-bottom'] = '0.1em',
			['border-radius'] = '6px',
			['border'] = '4px outset #525252',
			['background-color'] = 'var(--body-main, #313e59)',
			['transform'] = 'translateY(4px)',
			--['background-color'] = 'var(--body-border)',
		},
		sharedPaddingStyle = {
			['height'] = '0.25em',
			--['background-color'] = 'transparent',
			['background-color'] = 'var(--diff-context-background, #d0bd97)', -- should be same as sharedFieldStyle's bg
			--['border-inline'] = '2px solid var(--body-border)',
		},
		sharedFieldStyle = {
			['flex'] = '1',
			['text-align'] = 'center',
			--['border-inline'] = '1px solid var(--body-border)',
			['background-color'] = 'var(--diff-context-background, #d0bd97)', -- should be same as sharedFieldStyle's bg
			['padding'] = '2px 3px',
			--['margin-left'] = '-1px',
			['min-width'] = '0',	
		},
		rowWrapStyle = {
    		display = 'flex',
    		['flex-direction'] = 'column',
    		['gap'] = '0',
    		--['border-inline'] = '2px solid var(--body-border)',
    		--['transform'] = 'translateY(4px)',
    		['padding-top'] = '4px',
    		--['margin-bottom'] = '0.5em',
    		['min-height'] = '55px',
    		['background-color'] = 'var(--diff-context-background, #d0bd97)', -- should be same as sharedFieldStyle's bg
		},
		sectionStyle = {
			display = 'flex',
			['flex-direction'] = 'column',
			['gap'] = '8px',
			['flex'] = '1 1 auto',
			['min-width'] = '240px',
			['max-width'] = '240px',
			['min-height'] = '360px',
			['height'] = 'auto',
			['border'] = 'none',	
		},
		textSectionStyle = {
			['border-collapse'] = 'collapse',
			['background-color'] = 'var(--diff-context-background, #d0bd97)', -- should be same as sharedFieldStyle's bg
			--['border-inline'] = '2px solid var(--body-border)',
		},
		textSectionDataStyle = {
			display = 'flex',
			['background-color'] = 'var(--diff-context-background, #d0bd97)', -- should be same as sharedFieldStyle's bg
			--['border-inline'] = '2px solid var(--body-border)',
			['word-break'] = 'normal',
			['height'] = '100%',
			['padding'] = '4px 0',
		},
		gridSectionStyle = {
			['display'] = 'flex',
			['flex-direction'] = 'column',
			--['flex'] = '1',
			['justify-content'] = 'flex-start',
			--['min-height'] = '0px',
			--['max-height'] = '85px',
			['box-sizing'] = 'border-box',
			--['background-color'] = 'transparent',
			--['background-color'] = 'var(--body-main, #313e59)',
			['margin-bottom'] = '0.5em',
			--['border'] = '3px outset #525252',
		},
		cardStyle = {
			display = 'flex',
			['text-align'] = 'center',
			['flex-direction'] = 'column',
			['flex'] = '1',
			['min-height'] = '0',
			['height'] = '100%',
		},
		cardDataStyle = {
			display = 'flex',
			['flex'] = '1',
			['flex-direction'] = 'column',
			['border-radius'] = '0 0 8px',
			['border'] = '8px solid transparent',
			--['margin'] = '0 4px 4px 4px',
			['margin-bottom'] = '8px',
			--['border-top'] = 'none',
			['box-sizing'] = 'border-box',
			--['outline'] = '2px solid red',
			['background'] = 'linear-gradient(to bottom, var(--body-light, #d8ccb4) 0%, var(--body-light, #d8ccb4) 45%, var(--body-dark, #d0bd97) 70%, var(--body-dark, #d0bd97) 77%, var(--body-main, #313e59) 96%, var(--body-main, #313e59) 100%) padding-box, linear-gradient(to bottom, var(--body-light, #d8ccb4) 0%, var(--body-light, #d8ccb4) 10%, #000000 90%, #000000 100%) border-box',
		},
		nameStyle = {
			['background-color'] = 'var(--body-main, #313e59)',
			['font-size'] = '1.75em',
			['font-weight'] = 'bold',
			['line-height'] = 'normal',
			['border-radius'] = '6px',
			['border'] = '6px outset #525252',
			['text-align'] = 'center',
			--['margin'] = '0.25em 0 0.1em',
			--['margin-top'] = '0.25em',
			['position'] = 'relative', 
			--['width'] = '100%',
			['min-height'] = '40px',
		},
		combatLevelStyle = {
			['font-weight'] = 'normal',
			['padding'] = '0 20px',
			['margin-bottom'] = 'auto',
			['border-radius'] = '0 0 4px 4px',
			['border'] = '2px outset #525252',
			['background-color'] = 'var(--body-main, #313e59)',
			--['background-color'] = fieldBackgroundColor,
			['width'] = 'fit-content',
			['margin-inline'] = 'auto',
		},
	},
}

local default = STYLES[defaultStyle]
local selected = STYLES[selectedStyle]
local style = {}

for k, v in pairs(default) do
	style[k] = v
end

for k, v in pairs(selected) do
	style[k] = v
end

local sharedColumnStyle = {
	display = 'flex',
	['flex-direction'] = 'column',
	--['gap'] = '4px',
	['flex'] = '1',
}

local examineStyle = {
	display = 'flex',
	['font-size'] = '0.95em',
	['font-weight'] = 'normal',
	['font-style'] = 'italic',
	['text-align'] = 'left',
	['line-height'] = '1.1',
	['padding'] = '0px 4px',
	--['margin'] = '0.25em 0 0.1em',
	['margin-top'] = 'auto',
	['margin-left'] = 'auto',
	['margin-right'] = 'auto',
	--['margin-bottom'] = '0.3em',
	['min-height'] = '50px',
	['max-height'] = '60px',
	--['width'] = 'fit-content',
	--['width'] = '100%',
	--['max-width'] = '90%',
	['align-items'] = 'center',
	['justify-content'] = 'center',
	--['border-radius'] = '4px 4px 0px 0px',
	--['border'] = '1px outset #525252',
	--['border'] = '1px outset transparent',
	--['background-color'] = fieldBackgroundColor,
	--['background-color'] = 'var(--diff-context-background, #d0bd97)'
	['background-color'] = 'transparent',
}

local function trim(s)
	return s:match('^%s*(.-)%s*$')
end

local function versioned(args, key, default, fallback)
	local versionedKey = key .. (args.versionIndex or '')
	return args[versionedKey]
		or args[key]
		or (fallback and args[fallback .. (args.versionIndex or '')])
		or (fallback and args[fallback])
		or default
end

local function addTextSection(label, icon, items, flexGrow, leftWidth, rightWidth)
	local container = html.create('div')
		:addClass('text-section')
		:css(style.gridSectionStyle)

    if flexGrow then
    	container:css({
    		['flex-grow'] = '1',
    	})
    end

	container:tag('div')
		:addClass('infobox-subheader')
		:css(style.sharedSubheaderStyle)
		:wikitext(string.format("[[File:%s|20px|link=]] %s", icon, label))
	
	local textSectionData = container:tag('div')
		:addClass('text-section-data')
		:css(style.textSectionDataStyle)

	textSectionData:tag('div')
		:addClass('infobox-padding')
		:css(style.sharedPaddingStyle)
		:css({ ['border-inline'] = 'none', })

	local textContainer = nil
	
	local itemValCount = 0
	for _, item in ipairs(items) do
		local itemVal = item.val
		
		if itemVal ~= nil then
			itemValCount = itemValCount + 1
			if textContainer == nil then
				textContainer = textSectionData:tag('table')
				:addClass('text-table')
				:css(style.textSectionStyle)
				:css({ ['margin-right'] = 'auto', })
			end
			local update = item.update
			local itemTxt = item.txt or ''
			local itemIcon = item.icon or ''
			local title = item.title or itemIcon:gsub('%.png$', '')

			local iconString = ''
			if itemIcon ~= '' then
				-- THIS CHECK IS ONLY FOR THE FLAT ARMOUR PSEUDO IMAGE BEING HOSTED 
				-- ON IMGUR FOR TESTING PURPOSES. IF IT BECOMES USED IT SHOULD BE 
				-- HOSTED ON OSRS WIKI, REMOVE THIS CONDITION, AND UPDATE THE
				-- PASSED-IN ICON PARAM ACCORDINGLY
				if string.find(itemIcon, 'imgur') then
					iconString = itemIcon
				else
					iconString = string.format('[[File:%s|25x25px|left|link=%s|title=%s]] ', itemIcon, item.link or '', title)
				end
			end
			
			if update ~= nil then
				update = string.format(' ([[Update:%s|Update]])', update)
			end
			
			if string.find(itemTxt, 'Size', 1, true) and tonumber(itemVal) then
				itemVal = string.format('%dx%d', itemVal, itemVal)
			elseif string.find(itemTxt, 'XP bonus', 1, true) and tonumber(itemVal) then
				itemVal = string.format('+%.1f%%', itemVal)
			elseif string.find(itemTxt, 'Slayer XP', 1, true) and tonumber(itemVal) then
				itemVal = itemVal .. ' xp'
			elseif string.find(itemTxt, 'Poison', 1, true) or string.find(itemTxt, 'Venom', 1, true) or string.find(itemTxt, 'Freeze', 1, true) then
				if itemVal ~= edit and tonumber(itemVal) then
					itemVal = itemVal .. '% resistance'
				end
			elseif string.find(itemTxt, 'Cannons', 1, true) or string.find(itemTxt, 'Thralls', 1, true) or string.find(itemTxt, 'Burn', 1, true) then
				itemVal = string.lower(itemVal) == 'yes' and 'Immune' or itemVal
				itemVal = string.lower(itemVal) == 'no' and 'Not immune' or itemVal
			elseif string.find(itemTxt, 'Attribute', 1, true) then
				local newVal = ''
				for attribute in string.gmatch(trim(itemVal), '[^,]+') do
					attribute = string.upper(attribute:sub(1,1)) .. attribute:sub(2)
					newVal = newVal .. string.format('[[%s (attribute)|%s]], ', attribute, attribute)
				end
				itemVal = newVal:sub(1, -3)
			elseif string.find(itemTxt, 'Respawn', 1, true) and tonumber(itemVal) then
				itemVal = string.format('%d ticks (%.1f seconds)', itemVal, tonumber(itemVal)*0.6)
			end
			
			itemVal = string.gsub(itemVal, ',%s*', ', ')
			
		    local rowItem = textContainer:tag('tr')
		    	:addClass('row-item')
		    	:css({
		    		['vertical-align'] = 'top',
		    		['text-align'] = 'right',
		    		['flex-shrink'] = '0',
				})
			
			local rowIcon = rowItem:tag('td')
				:wikitext(iconString)
			
			local rowText = rowItem:tag('th')
				:css({
					--['text-align'] = 'center',
					['width'] = leftWidth or '33%',
					['text-align'] = 'right',
					['padding-left'] = '0',
				})
				:wikitext(itemTxt)
				
			if iconString and iconString ~= '' then
				rowText:css({ ['width'] = 'auto', })
			end
				
			local rowVal = rowItem:tag('td')
				:css({
					['text-align'] = 'left',
					['width'] = rightWidth or '67%',
				})
				:wikitext(tostring(itemVal))
				
			if itemTxt == 'Released' then
				rowVal:wikitext(update or '(Update unknown)')
			end
		end
	end
	
    if itemValCount == 0 then
		textSectionData:css({ ['background-color'] = 'var(--table-na-background)', })
		textSectionData:css({
			['align-items'] = 'center',
			['justify-content'] = 'center',
			['color'] = 'var(--table-na-color)',
			['margin'] = '0',
		})
			:wikitext('<small>None</small>')
	end

	textSectionData:tag('div')
		:addClass('infobox-padding')
		:css(style.sharedPaddingStyle)
		:css({ ['border-inline'] = 'none', })

	return container
end

local function addGridSection(label, icon, items, flexGrow)
	local container = html.create('div')
	:addClass('grid-section')
	:css(style.gridSectionStyle)

    if flexGrow then
    	container:css({
    		['flex'] = '1',
    		['height'] = '100%',
    	})
    end

	container:tag('div')
		:addClass('infobox-subheader')
		:css(style.sharedSubheaderStyle)
		:wikitext(string.format("[[File:%s|20px|link=]] %s", icon, label))
	--[[
	container:tag('div')
		:addClass('infobox-padding')
		:css(style.sharedPaddingStyle)
	]]
    local rowWrap = container:tag('div')
    	:addClass('row-wrap')
    	:css(style.rowWrapStyle)

	if flexGrow then
    	rowWrap:css({ ['flex'] = '1' })
    end

	local rowIcons = rowWrap:tag('div')
		:addClass('row-icons')
		:css({ display = 'flex', ['gap'] = '0' })
	local rowVals = rowWrap:tag('div')
		:addClass('row-vals')
		:css({ display = 'flex', ['gap'] = '0' })
	
	if flexGrow then
		rowVals:css({ ['flex'] = '1' })
	end

	local itemCount = #items
	local itemValCount = 0
	for i, item in ipairs(items) do
		local itemVal = item.val
		
		if itemVal ~= nil then
			itemValCount = itemValCount + 1
			local itemIcon = item.icon or ''
			local title = item.title or item.icon:gsub('%.png$', '')
			local rowIconsContainer = rowIcons:tag('div')
				:addClass('row-icons-container')
				:css(style.sharedFieldStyle)
	
			if i == 1 then
				rowIconsContainer:css({ ['border-left'] = 'none' })
			elseif i == itemCount then
				rowIconsContainer:css({ ['border-right'] = 'none' })
			end
			
			if itemIcon and itemIcon ~= '' then
				-- THIS CHECK IS ONLY FOR THE FLAT ARMOUR PSEUDO IMAGE BEING HOSTED 
				-- ON IMGUR FOR TESTING PURPOSES. IF IT BECOMES USED IT SHOULD BE 
				-- HOSTED ON OSRS WIKI, REMOVE THIS CONDITION, AND UPDATE THE
				-- PASSED-IN ICON PARAM ACCORDINGLY
				if string.find(itemIcon, 'imgur') then
					rowIconsContainer:wikitext(item.icon)
				else
					rowIconsContainer:wikitext(string.format('[[File:%s|25x25px|center|link=%s|title=%s]]', item.icon, item.link or '', title))
				end
			end
	
			local rowValsContainer = rowVals:tag('div')
					:addClass('row-vals-container')
					:css(style.sharedFieldStyle)
					:css({
						['display'] = 'flex',
						--['align-items'] = 'center',
						['justify-content'] = 'center',
						['padding'] = '1px 3px',
					})
			
			if i == 1 then
				rowValsContainer:css({ ['border-left'] = 'none' })
			elseif i == itemCount then
				rowValsContainer:css({ ['border-right'] = 'none' })
			end
			
			rowValsContainer:tag('div')
				:wikitext(itemVal)
		end
	end
	
	if itemValCount == 0 then
		rowWrap:css({ ['background-color'] = 'var(--table-na-background)', ['margin'] = '0', })
		rowVals:css({
			['align-items'] = 'center',
			['justify-content'] = 'center',
			['color'] = 'var(--table-na-color)',
		})
			:wikitext('<small>None</small>')
	end
	
	--[[
	rowWrap:tag('div')
		:addClass('infobox-padding')
		:css(style.sharedPaddingStyle)
	]]
	return container
end

local function addAttackRow(attackTable, name, maxHit, speed)
	local row = attackTable:tag('tr')
		:addClass('table-attack-row')
		:css({ ['text-align'] = 'center' })
	
	row:tag('td')
		:wikitext(name or edit)
		
	row:tag('td')
		:wikitext(maxHit or edit)
	
	local speedCell = row:tag('td')
	if speed then
		if tonumber(speed) then
			speedCell:wikitext(speed .. (tonumber(speed) > 1 and ' ticks' or ' tick'))
		else
			speedCell:wikitext(speed)
		end
	else
		speedCell:wikitext(edit)
	end
end

local function addAttacksSection(label, icon, baseAttackStyle, baseMaxHit, baseAttackSpeed, attacks, flexGrow)
	local container = html.create('div')
	:addClass('table-section')
	:css(style.gridSectionStyle)

    if flexGrow then
    	container:css({
    		['flex'] = '1',
    		['height'] = '100%',
    	})
    end

	container:tag('div')
		:addClass('infobox-subheader')
		:css(style.sharedSubheaderStyle)
		:wikitext(string.format("[[File:%s|20px|link=]] %s", icon, label))
	--[[
	container:tag('div')
		:addClass('infobox-padding')
		:css(style.sharedPaddingStyle)
	]]
    local tableContainer = container:tag('div')
    	:addClass('table-container')
    	:css(style.rowWrapStyle)

	if flexGrow then
    	tableContainer:css({ ['flex'] = '1' })
	end

	local tableTable = tableContainer:tag('table')
		:addClass('table-table')
		:css({
			--['width'] = '100%',
			--['table-layout'] = 'fixed',
			['width'] = 'auto',
			['table-layout'] = 'auto',
			['border-collapse'] = 'collapse',
		})
		
	-- build table headers
	local tableHeaderRow = tableTable:tag('tr')
		:addClass('table-header-row')
	local headers = {
		{ val = 'Melee.png', iconLink = 'Combat Options', title = 'Attack style' },
		{ val = '[[Monster maximum hit|Max hit]]', iconLink = '', title = 'Max hit' },
		{ val = 'Attack Speed icon.png', iconLink = 'Attack_speed#Monster_attack_speeds', title = 'Attack speed' },
	}
	local attackStylesWidth = '9em'
	local headerCount = #headers
	for i, header in ipairs(headers) do
		local tableHeader = tableHeaderRow:tag('th')
			:css({ ['min-width'] = '2.5em' })
		local headerVal = header.val
		if string.find(headerVal, '.png') then
			tableHeader:wikitext(string.format('[[File:%s|25x25px|center|link=%s|title=%s]]', headerVal, header.iconLink, header.title))
			if header.title == 'Attack style' then
				tableHeader:css({ ['min-width'] = '6em' })
			end
		else
			tableHeader:wikitext(headerVal)
				:css({ ['vertical-align'] = 'middle', ['text-align'] = 'center', ['height'] = 'auto', ['width'] = 'sdfg' })
		end

		if i == 1 then
			tableHeader:css({ ['border-left'] = 'none' })
		elseif i == headerCount then
			tableHeader:css({ ['border-right'] = 'none' })			
		end

--		if header.title == 'Attack style' then
--			tableHeader:css({ ['width'] = attackStylesWidth, })
--		end
	end
	
	tableTable:tag('tr')
		:addClass('infobox-padding')
		:css(style.sharedPaddingStyle)
		:css({ ['height'] = '0.5em', ['border-bottom'] = '2px solid var(--body-dark)', ['border-inline'] = '4px solid transparent' })
		
	tableTable:tag('tr')
		:addClass('infobox-padding')
		:css(style.sharedPaddingStyle)
		:css({ ['height'] = '0.25em', ['border-top'] = '2px solid var(--body-dark)', ['border-inline'] = '4px solid transparent' })
	
	-- build the first row for the base auto attack if attacks is not defined
	if attacks == nil or attacks == ''  then
		addAttackRow(tableTable, baseAttackStyle, baseMaxHit, baseAttackSpeed)
	else
		local styleVal, maxVal, speedVal
		local i = 0
		for val in string.gmatch(attacks .. ',', '(.-),') do
			val = trim(val)
			mw.log('val=' .. val)
			i = i + 1
			if i%3 == 1 then
				styleVal = val
			elseif i%3 == 2 then
				maxVal = val
			elseif i%3 == 0 then
				speedVal = val
				addAttackRow(tableTable, styleVal, maxVal, speedVal)
			end
		end
	end
	--[=[
	local itemCount = #items
	for i, item in ipairs(items) do
		local tableRowsContainer = tableTable:tag('div')
				:addClass('table-rows-container')
				:css(style.sharedFieldStyle)
	        	:css({
	        		['display'] = 'flex',
	        		--['align-items'] = 'center',
	        		--['justify-content'] = 'center',
	        		['padding'] = '1px 0',
	        		['flex-direction'] = 'column',
	        		['border-inline'] = 'none',
				})
	
		local itemVal = item.val
		if itemVal ~= nil then
			local valCount = 0
			for val in string.gmatch(trim(itemVal or ''), '[^,]+') do
				valCount = valCount + 1
				
				if key and key == 'attack speeds' and tonumber(val) then
					val = val .. ' ticks'
				end
				
				local rowVal = tableRow:tag('td')
					:addClass('row-val')
					:wikitext(val)
					
				if key and key == 'attack styles' then
					rowVal:css({ ['min-width'] = attackStylesMinWidth, })
				end
				
				if i == 1 then
					rowVal:css({ ['border-left'] = 'none' })
				elseif i == itemCount then
					rowVal:css({ ['border-right'] = 'none' })
				end
			end
		end
	end
	]=]
	--[[
	container:tag('div')
		:addClass('infobox-padding')
		:css(style.sharedPaddingStyle)
	]]
	return container
end

local function wrapSection(section)
	return html.create('div')
		:addClass('section-wrapper')
		:css(style.sectionStyle)
		:node(section)
end

function p._main(args)
	local container = html.create('div')
		:addClass('infobox')
		:css({
            ['background-color'] = 'var(--navbox-background, #3e362f)',
            --['background-color'] = '#5b492f',
			['float'] = 'none',
			['margin'] = inTabber and '0 auto' or '0',
			['box-sizing'] = 'border-box',
			['padding'] = '0.75em',
			['max-width'] = '100%',
            ['width'] = 'fit-content',
            ['height'] = 'fit-content',
            ['border'] = 'none',
		})

	local topTable = container:tag('div')
		:addClass('top-table')
		:css(style.topTableStyle)
	
	--local unknown = 'Unknown'
	local unknown = edit
	local members = string.lower(args.members or unknown) == 'yes' and '[[File:Member icon.png|link=Members]]' or '[[File:Free-to-play icon.png|link=Free-to-play]]'
	local name = args['name' .. (args.versionIndex or unknown)] or args.name
	local image = args['image' .. (args.versionIndex or unknown)] or args.image
	local examine = args['examine' .. (args.versionIndex or unknown)] or args.examine
	
	local card = html.create('div')
		:addClass('monster-card')
		:css(style.cardStyle)

	local nameContainer = card:tag('div')
		:addClass('infobox-subheader')
		:css(style.nameStyle)
	
	-- Name
	nameContainer:tag('div')
		:css({
			['position'] = 'absolute',
			['width'] = '100%',
			['top'] = '50%',
			['transform'] = 'translateY(-50%)',
		})
		:wikitext(name)
	
	-- Members
	nameContainer:tag('div')
		:css({
			['position'] = 'absolute',
			['width'] = '100%',
			--['left'] = '0',
			--['padding-left'] = '4px',
			--['padding-top'] = '20px',
			['top'] = '15%',
			['transform'] = 'translateY(-90%)',
		})
		:wikitext(members)
	
	local cardDataContainer = card:tag('div')
		:addClass('card-data-container')
		:css(style.cardDataStyle)
		:css({ ['border-top'] = 'none' })
	
	--[[
	local combatContainer = html.create('div')
		:addClass('empty-container')
		:css({
			['display'] = 'flex',
			['align-items'] = 'center',
			['justify-content'] = 'center',
		})
	]]
	cardDataContainer:tag('div')
		:addClass('combat-level')
		:css(style.combatLevelStyle)
		:css({ ['border-top'] = 'none' })
		:wikitext("[[File:Attack style icon.png|link=Combat level]] '''Lvl: '''" .. tostring(versioned(args,'combat', 'N/A')))
		
	--cardDataContainer:node(combatContainer)
	
	if image then
		local image_size_str = '|220px'
		if image:find('|%d+x?%d*px') then
			image = image:gsub('|%d+x?%d*px', image_size_str)
		else
			image = image:gsub('^(%[%[File:[^|%]]+)', '%1'..image_size_str)
		end
		cardDataContainer:tag('div')
			:addClass('infobox-image infobox-full-width-content card-image')
			:css({
				display = 'flex',
				['justify-content'] = 'center',
				['align-items'] = 'center',
				['max-width'] = '100%',
				['min-height'] = '0',
				['flex-grow'] = '1',
			})
			:wikitext(image)
	end
	--[=[
	card:tag('div')
		:addClass('infobox-subheader')
		:css(examineStyle)
		:wikitext(examine or '')
	]=]
	local showMonsterCard = true
	local showMonsterInfo = false
	local showSlayerInfo = false
	local metaGroup = html.create('div')
		:css(sharedColumnStyle)
		if showMonsterInfo then
			metaGroup:node(addTextSection('Monster info', 'Lumbridge Guide icon.png', {
				--{txt = 'Update', val = versioned(args, 'update'), icon = '', link = ''},
				{txt = 'Released', val = versioned(args, 'release'), update = versioned(args, 'update')},
				{txt = '[[Game_square#Combat|Size]]', val = versioned(args, 'size')},
				{txt = '[[Examine]]', val = versioned(args, 'examine')},
				{txt = 'League Region', val = versioned(args, 'leagueRegion')},
				{txt = 'Monster ID', val = versioned(args, 'id')},
			}, false, '32%', '68%'))
		end
		metaGroup:node(addTextSection('Combat info', 'Combat icon.png', {
			{txt = '[[Combat level]]', val = versioned(args, 'combat', unknown)},
			{txt = '[[Game_square#Combat|Size]]', val = versioned(args, 'size', unknown)},
			{txt = '[[Monster attribute|Attribute]]', val = versioned(args, 'attributes')},
			{txt = '[[Demonbane vulnerability]]', val = versioned(args, 'demonbanevuln')},
			{txt = '[[Combat#PvM_bonus_experience|XP bonus]]', val = versioned(args, 'xpbonus', unknown)},
			{txt = '[[Aggressiveness|Aggressive]]', val = versioned(args, 'aggressive', unknown)},
			{txt = '[[Poison|Poisonous]]', val = versioned(args, 'poisonous', unknown)},
			{txt = 'Respawn', val = versioned(args, 'respawn', unknown)},
		}, true, '35%', '65%'))
		if showSlayerInfo then
			metaGroup:node(addTextSection('Slayer info', 'Slayer icon.png', {
				{txt = '[[Slayer|Slayer level]]', val = versioned(args, 'slaylvl', 'N/A')},
				{txt = '[[Slayer|Slayer XP]]', val = versioned(args, 'slayxp', 'N/A')},
				{txt = '[[Slayer_task#List_of_assignments|Category]]', val = versioned(args, 'cat', 'N/A')},
				{txt = '[[Slayer Master|Assigned by]]', val = versioned(args, 'assignedby', 'N/A')},
			}, true, '35%', '65%'))
		end
	local defGroup = html.create('div')
		:css(sharedColumnStyle)
		:node(addGridSection('Melee defence', 'Defence icon.png', {
			{ val = versioned(args, 'dstab', unknown), icon = 'White_dagger.png', link = 'Stab_weapons' },
			{ val = versioned(args, 'dslash', unknown), icon = 'White_scimitar.png', link = 'Slash weapons' },
			{ val = versioned(args, 'dcrush', unknown), icon = 'White_warhammer.png', link = 'Crush weapons' }
		}))
	
		local weaknessVal = versioned(args, 'elementalweaknesspercent')
        local weaknessType = versioned(args, 'elementalweaknesstype')
        local showWeakness = weaknessVal and weaknessVal:match('%S') and weaknessType and weaknessType:match('%S')
        local magicDefItems = {}
        
        table.insert(magicDefItems, { val = versioned(args, 'dmagic', unknown), icon = 'Magic icon.png', link = 'Magic' })
        
        if showWeakness then
        	table.insert(magicDefItems, {
        		val = weaknessVal:match('%%') and weaknessVal or (weaknessVal .. '%'),
        		icon = weaknessType:lower():match('air') and 'Air rune.png'
        			or weaknessType:lower():match('water') and 'Water rune.png'
        			or weaknessType:lower():match('earth') and 'Earth rune.png'
        			or weaknessType:lower():match('fire') and 'Fire rune.png'
        			or 'Pure essence.png',
        		link = 'Elemental_weakness'
        	})
        else
        	table.insert(magicDefItems, {val = 'No elemental weakness', icon = 'Pure essence.png', link = 'Elemental_weakness' })
        end
		
		defGroup:node(addGridSection('Magic defence', 'Magic defence icon.png', magicDefItems))
		:node(addGridSection('Ranged defence', 'Ranged defence icon.png', {
			{ val = versioned(args, 'dlight', unknown, 'drange'), icon = 'Steel_dart.png', link = 'Ranged_weapons#Light' },
			{ val = versioned(args, 'dstandard', unknown, 'drange'), icon = 'Steel_arrow_5.png', link = 'Ranged_weapons#Standard' },
			{ val = versioned(args, 'dheavy', unknown, 'drange'), icon = 'Steel_bolts_5.png', link = 'Ranged_weapons#Heavy' }
		}))
		
		:node(addGridSection('Stat reduction caps', 'Uncharge hitsplat.png', {
			{ val = versioned(args, 'attcap'), icon = 'Attack icon.png', link = 'Attack' },
			{ val = versioned(args, 'strcap'), icon = 'Strength icon.png', link = 'Strength' },
			{ val = versioned(args, 'defcap'), icon = 'Defence icon.png', link = 'Defence' },
		}, true))
	
	local otherGroup = html.create('div')
		:css(sharedColumnStyle)
		:node(addTextSection('Immunities and resistances', 'Violet hitsplat.png', {
			{ txt = '[[Poison]]', val = versioned(args, 'poisonresistance', unknown), icon = 'Poison_hitsplat.png', link = 'Poison' },
			{ txt = '[[Venom]]', val = versioned(args, 'venomresistance', unknown), icon = 'Venom_hitsplat.png', link = 'Venom' },
			{ txt = '[[Cannons]]', val = versioned(args, 'immunecannon', unknown), icon = 'Cannon barrels.png', link = 'Cannons' },
			{ txt = '[[Thrall|Thralls]]', val = versioned(args, 'immunethrall', unknown), icon = 'Resurrect Greater Ghost.png', link = 'Thrall' },
			{ txt = '[[Burn]]', val = versioned(args, 'immuneburn', unknown), icon = 'Burn_hitsplat.png', link = 'Burn' },
			{ txt = '[[Freeze]]', val = versioned(args, 'freezeresistance', unknown), icon = 'Ice_Barrage.png', link = 'Freeze' },
			{ txt = '[[Flat armour]]', val = versioned(args, 'flatarmour', unknown), icon = 'https://i.imgur.com/EKUmOxk.png', link = 'Flat_armour', title = 'Flat armour' },
			{ txt = '[[Magic resistance]]', val = versioned(args, 'magicresistance', unknown), icon = 'Magic defence icon.png', link = 'Magic_resistance' },
		}, true, '45%', '55%'))
		--[=[
		:node(addTextSection('Damage mitigation', 'Zero damage hitsplat.png', {
			{ txt = '[[Flat armour]]', val = versioned(args, 'flatarmour'), icon = 'https://i.imgur.com/EKUmOxk.png', link = 'Flat_armour', title = 'Flat armour' },
			{ txt = '[[Magic resistance]]', val = versioned(args, 'magicresistance'), icon = 'Magic defence icon.png', link = 'Magic_resistance' },
		}, true, '45%', '55%'))
		]=]
	local combatGroup = html.create('div')
		:css(sharedColumnStyle)
		:node(addGridSection('Combat stats', 'Combat icon.png', {
			{ val = versioned(args, 'hitpoints', unknown), icon = 'Hitpoints icon.png', link = 'Hitpoints' },
			{ val = versioned(args, 'att', unknown), icon = 'Attack icon.png', link = 'Attack' },
			{ val = versioned(args, 'str', unknown), icon = 'Strength icon.png', link = 'Strength' },
			{ val = versioned(args, 'def', unknown), icon = 'Defence icon.png', link = 'Defence' },
			{ val = versioned(args, 'mage', unknown), icon = 'Magic icon.png', link = 'Magic' },
			{ val = versioned(args, 'range', unknown), icon = 'Ranged icon.png', link = 'Ranged' }
		}))
		:node(addGridSection('Aggressive stats', 'Attack icon.png', {
			{ val = versioned(args, 'attbns', unknown), icon = 'Attack icon.png', link = 'Attack' },
			{ val = versioned(args, 'strbns', unknown), icon = 'Strength icon.png', link = 'Strength' },
			{ val = versioned(args, 'amagic', unknown), icon = 'Magic icon.png', link = 'Magic' },
			{ val = versioned(args, 'mbns', unknown), icon = 'Magic Damage icon.png', link = 'Magic_Damage' },
			{ val = versioned(args, 'arange', unknown), icon = 'Ranged icon.png', link = 'Ranged' },
			{ val = versioned(args, 'rngbns', unknown), icon = 'Ranged Strength icon.png', link = 'Ranged_Strength' }
		}))
		:node(addAttacksSection('Attack Info', 'Damage_hitsplat.png', 
			versioned(args, 'attack style'), 
			versioned(args, 'max hit'), 
			versioned(args, 'attack speed'), 
			versioned(args, 'attacks'), 
			true))
	
	if showMonsterCard then
		topTable:node(wrapSection(card))
	end
	topTable:node(wrapSection(metaGroup))
	topTable:node(wrapSection(combatGroup))
	topTable:node(wrapSection(defGroup))
	topTable:node(wrapSection(otherGroup))
	
	return tostring(container)
end

function p.main(frame)
	-- NOTE: This was old code from the original module which had a parentArgs
	-- table variable become a shallow copy of the passed-in args for some reason.
	-- I've since changed it to the normal way of referencing the passed-in args
	-- and everything seems to still work, but keeping this here in the meantime
	-- in case a shallow copy actually was needed for some edge case.
	----------------------------------------------------------------------------
	--local parentArgs = frame:getParent().args
	--local args = {}
	--for k, v in pairs(parentArgs) do args[k] = v end
	
	local args = frame:getParent().args

	local versions = {}
	for i = 1, 10 do
		local key = 'version' .. i
		if args[key] then table.insert(versions, { name = args[key], index = i }) end
	end

	if #versions == 0 then
		return p._main(args)
	end

	local tabber = {}
	for _, v in ipairs(versions) do
		local subargs = {}
		for k, val in pairs(args) do
			local numbered = k .. v.index
			subargs[k] = args[numbered] or val
			subargs.versionIndex = v.index
		end
		table.insert(tabber, string.format("%s=%s", v.name, p._main(subargs)))
	end

	return tostring(mw.html.create('div')
		:addClass('infobox-tabber-wrapper')
		:css{ width = '100%', ['max-width'] = '100%', ['overflow-x'] = 'auto' }
		:wikitext(frame:extensionTag('tabber', table.concat(tabber, '|-|')))) .. frame:expandTemplate{ title = 'Notelist' }
end

return p