-- <nowiki>
-- Implements {{Recolours}}
--

local p = {}

function p.main(frame)
    local args = frame:getParent().args
    return p._main(args)
end

function p._main(args)
    local colourPrefix = 'colour'
    local namePrefix = 'name'
    local limit = tonumber(args.limit) or 16
    local rows = tonumber(args.rows) or 4
    local tbl = mw.html.create('table')
            :addClass('recolour-table')
    local row
    local curArg
    
    for i=1, limit do
        curColour = args[colourPrefix .. tostring(i)] or '#fff'
        curName = args[namePrefix .. tostring(i)] or 'White'

        if i % rows == 1 then
            if row then
                tbl = row:done()
                        :tag('tr')
                            :addClass('rec-empty-row')
                            :tag('td')
                                :addClass('rec-empty-cell')
                                :done()
                            :done()
            end
            
            row = tbl:tag('tr')
        end
        
        row:tag('td')
            :addClass('rec-cell')
            :css('background', curColour)
            :attr('title', curName)
            :done()
        
        if i % rows ~= 0 then
            row:tag('td')
                :addClass('rec-empty-cell')
                :done()
        end
    
    end
    
    return tostring(tbl:allDone())
end

return p