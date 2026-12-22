-- <nowiki>
-- implements [[Template:Bank value]]

local exg = require('Module:Exchange')._price
local commas = require('Module:Addcommas')._add

local p = {}

local total, tbl

local function gep(item, qty)
    local success, price = pcall(exg, item)
    if success then
		return price * tonumber(qty)
    else
		return 0
    end
end

local function plink(item)
    return '[[File:' .. item .. '.png|link=' .. item .. ']] [[' .. item .. ']]'
end

local function row(item, qty)
    local price  = gep(item, qty)
    tbl 	:tag('tr')
                :tag('td')
                    :wikitext(plink(item))
                :done()
                :tag('td')
                    :css('text-align','right')
                    :wikitext(qty)
                :done()
                :tag('td')
                    :css('text-align','right')
                    :wikitext(commas(price))
                :done()
            :done()
    total = total + price
end

p.main = function(frame)
    local args = frame:getParent().args
    total = 0
    tbl = mw.html.create('table')

    if args.align then
        tbl:css('float', args.align)
    end

    if args.style then
        tbl:cssText(args.style)
    end

    if args.class then
        tbl:addClass(args.class)
    else
        tbl:addClass('sortable mw-collapsible')
    end

    tbl:addClass('wikitable')
            :tag('caption')
                :wikitext(args.title or 'Bank value')
            :done()
            :tag('tr')
                :tag('th')
                    :wikitext('Item')
                :done()
                :tag('th')
                    :wikitext('Quantity')
                :done()
                :tag('th')
                    :wikitext('Value')
                :done()
            :done()
        :done()
    if args.coins and tonumber(args.coins) then
        tbl:tag('tr')
                :tag('td')
                    :attr('colspan', '2')
                    :wikitext('[[File:Coins 10000.png]] [[Coins]]')
                :done()
                :tag('td')
                    :css('text-align','right')
                    :wikitext(commas(tonumber(args.coins)))
                :done()
            :done()
        total = total + tonumber(args.coins)
    end

    local i = 1
    while args[i] and args[i+1] do
        row(args[i], args[i+1])
        i = i + 2
    end

    tbl   :tag('tr')
                :addClass('sortbottom')
                :tag('th')
                    :attr('colspan', '2')
                    :wikitext('Total')
                :done()
                :tag('th')
                    :css('text-align','right')
                    :wikitext(commas(total))
                :done()
            :done()

    return tbl
end
return p
-- </nowiki>