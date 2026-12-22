-- <nowiki>
local p = {}

local tables = require('Module:Tables')
local styles = {
	feat = { text = "F", class = "featured" },
	ref  = { text = "R", class = "referenced" },
	['not'] = { class = "absent" },
};

local function makecell(kind, width)
	local style = styles[kind] or {};
	return {
		text = style.text,
		attr = {
			class = "tpl-qspt-char-" .. style.class,
			colspan = width,
		},
	};
end

function p.maketable(frame)
    local args = frame:getParent().args
    local series = args.series
	local showchatheads = args.hidechatheads ~= "yes"
	local startColOffset = showchatheads and 2 or 1
    local questcount = 0
    local characters = {{{text = 'Character', tag = 'th', attr = {rowspan = 2, colspan = showchatheads and 2 or nil}, css = {['font-size'] = '18px'}}}, {false}}
    for i=1,100 do
        if args['questname'..i] then
            questcount = questcount + 1
                local name = args['questname'..i]
                local icon = args['questicon'..i] == 'default' and 'Quest icon' or name..' icon'
                local abbr = name
                if args['questabbr'..i] ~= '' then
                   abbr = args['questabbr'..i] 
                end
                local template = frame:expandTemplate{title = 'QuestIcon', args = {name, pic = icon, txt = abbr, newline = 'yes'}}
                characters[2][i+1] = {text = template, tag = 'th'}
        else
            break
        end
    end
    characters[1][2] = {text = series and '[['..series..'|'..'Quests]]' or 'Quests', tag = 'th', attr = {colspan = questcount}, css = {['font-size'] = '17px'}}
    for i=1,1000 do
        if args['charname'..i] then
            local name = args['charname'..i]
            local chathead = args['charhead'..i]
            local alt = args['charalt'..i] or name
            local nameandalt = '[['..name..']]'
            local chatheadIcon = ''
            
            if args['charalt'..i] ~= '' then
                nameandalt = '[['..name..'|'..alt..']]'
            end

			-- This can't use [[Template:Chathead link table]] directly
			-- as that assumes wikitable syntax, whereas this module uses
			-- HTML table syntax, and the former doesn't work inside the latter
			if showchatheads and args['charhead'..i] ~= 'not' then
				chatheadIcon = frame:expandTemplate{title = 'chatlp', args = {name, pic = chathead, txt = alt}}
			end

            characters[i+2] = {}
			if showchatheads then
				characters[i+2][1] = {
					attr = { class = "plinkt-image no-border" },
					text = chatheadIcon
				}
				characters[i+2][2] = {
					attr = { class = "plinkt-link no-border" },
					text = nameandalt
				}
			else
                characters[i+2][1] = {text = nameandalt}
			end
            local unique = 1
            for j=1,questcount do
                local arg = args['char'..i..'quest'..j]
                if j > 1 and arg == args['char'..i..'quest'..(j-1)] then
					characters[i+2][unique+startColOffset] = makecell(arg, characters[i+2][unique+startColOffset].attr.colspan + 1)
                    characters[i+2][j+startColOffset] = false
                else
					characters[i+2][j+startColOffset] = makecell(arg, 1)
                    unique = j
                end
            end
        else
            break
        end
    end
    footer = tostring(mw.html.create( 'span' ):wikitext( "''Green with the letter \"F\" denotes a character featuring in that quest.''" ):css({color = 'green'}):done())
    footer = footer..'<br />'
    footer = footer..tostring(mw.html.create( 'span' ):wikitext( "''Orange with an italicised \"R\" denotes they are only referenced.''" ):css({color = 'orange'}):done())
    table.insert(characters, {{text = footer, tag = 'th', attr = {colspan = questcount + startColOffset}}})
    local charactertable = mw.html.create('table'):addClass('wikitable')
		:addClass("tpl-qspt-table")
    tables._table(charactertable, characters)
    return tostring(charactertable)
end
return p