-- <nowiki>
local p = {}
local dpl = require( 'Module:DPLlua' )
local tooltip = require('Module:Tooltip')
local hasContent = require('Module:Paramtest').has_content
require( 'Module:Mw.html extension' )

function p.main( frame )
    local args = frame.args
    return p._main( args )
end

local function getTemplateArg(pageTitle, argsName)
	local tData = dpl.ask{
        namespace = 'Module',
        uses = 'Template:Helper module',
        titlematch = pageTitle:gsub('Module:', ''),
        include = '{Helper module}:' .. argsName
    }
    return tData[1].include['Helper module'][argsName]
end

local function restoreMarkers(helperModules)
	for _, modData in ipairs(helperModules) do
    	local tData = modData.include['Helper module']
		for fName, fData in pairs(tData) do
			if fName:lower() ~= 'example' then
				for stripmarker in string.gmatch(fData, '\127\'"`UNIQ%-%-(%w+)%-%x+%-QINU`"\'\127')	do
					if stripmarker ~= 'nowiki' then
					    tData[fName] = getTemplateArg(modData.title, fName)
					    break
					end
				end
			end
		end
	end
end

function p._main( args )
    local hlevel = tonumber( args.hlevel or '' ) or 2
    local helperModules = dpl.ask{
        namespace = 'Module',
        uses = 'Template:Helper module',
        titlematch = '%/doc',
        nottitlematch = 'Exchange/%|Exchange historical/%|Sandbox/%',
        ordermethod = 'title',
        include = '{Helper module}, {Helper module}:example',
        allowcachedresults = true,
        cacheperiod = 604800 -- One week
    }
    
    restoreMarkers(helperModules)

    local tbl = mw.html.create( 'table' ):addClass( 'wikitable' ):css( 'width', '100%' )
    tbl:tag( 'tr' )
        :tag( 'th' ):wikitext( 'Module' ):done()
        :tag( 'th' ):wikitext( 'Function' ):done()
        :tag( 'th' ):wikitext( 'Use' ):done()
        :tag( 'th' ):wikitext( 'Example' ):done()

    for _, module in ipairs( helperModules ) do
        local include = module.include['Helper module']

        if include.name and include.name ~= '' then
            local index = 1
            local funcData = {}
            local moduleName = string.format( "<h%d style='display:inline; font-size:1em; position:absolute; top:0; opacity:0;'><span style='display:none'>%s</span></h%d>[[%s|%s]]",
                hlevel,
                'Module:' .. include.name,
                hlevel,
                'Module:' .. include.name,
                include.name
            )
            local example = ''
            if hasContent(include.example) then 
            	example = tostring(tooltip._span{ name = module.title, alt = 'Show' })
            	.. tostring(tooltip._div{ name = module.title, limitwidth = 'no', content = '<br>' .. include.example })
			end

            while include[ 'fname'..index ] do
                local fname = mw.text.split( mw.text.unstripNoWiki( include[ 'fname'..index ] ), ';;', true )

                for i = 1, #fname do
                    local overload = mw.text.trim( fname[i] )
                    local name = overload:match( '^(.-)[%({]' ) or overload
                    local arg = overload:gsub( name, '' )

                    if name:match( '%S' ) then
                        if i ==1 then
                            fname[i] = string.format( "<h%d style='display:inline; font-size:1em; position:absolute; top:0; opacity:0;'><span style='display:none'>%s</span></h%d><code>'''%s'''%s</code>",
                                hlevel + 1,
                                name,
                                hlevel + 1,
                                name,
                                mw.getCurrentFrame():extensionTag( 'nowiki', arg )
                            )
                        else
                            fname[i] = string.format( "<code>'''%s'''%s</code>",
                                name,
                                mw.getCurrentFrame():extensionTag( 'nowiki', arg )
                            )
                        end
                    else
                        fname[i] = string.format( "<code>%s</code>", mw.getCurrentFrame():extensionTag( 'nowiki', arg ) )
                    end
                end

                local fdata = {
                    fname = table.concat( fname, '<br>' ),
                    fuse = include[ 'fuse'..index ],
                }

                table.insert( funcData, fdata )
                index = index + 1
            end

            for i, func in ipairs( funcData ) do
                tbl:tag( 'tr' )
                    :IF( i == 1 )
                        :tag( 'td' )
                            :attr( 'rowspan', #funcData )
                            :css( 'position', 'relative' )
                            :wikitext( moduleName )
                        :done()
                    :END()
                    :tag( 'td' ):wikitext( func.fname ):css( 'position', 'relative' ):done()
                    :tag( 'td' ):wikitext( func.fuse ):done()
                    :IF( i == 1 )
                        :tag( 'td' )
                            :attr( 'rowspan', #funcData )
                            :wikitext( example )
                        :done()
                    :END()
            end
        end
    end

    return mw.getCurrentFrame():preprocess(tostring( tbl ))
end

return p
-- </nowiki>