-- <nowiki>
require("Module:Mw.html extension")
local p = {}

local commas = require("Module:Addcommas")._add
local params = require("Module:Paramtest")
local yesNo = require("Module:Yesno")
local currencyImage = require("Module:Currency Image")

local p2pIcon = '[[File:P2P icon.png|25px|frameless|link=Members|alt=Members]]'
local f2pIcon = '[[File:F2P icon.png|25px|frameless|link=Free-to-play|alt=Free-to-play]]'
local packIcon = ' [[File:Empty sack pack.png|25px|frameless|link=Item pack|alt=Item pack]]'

local function editbutton(title)
    if title == "" then
        return ""
    end

    local originalTitle = mw.title.getCurrentTitle().fullText
    originalTitle = originalTitle:gsub("([^%w])", "%%%1")
    originalTitle = originalTitle:gsub(' ', '_')

    local link = mw.title.getCurrentTitle():fullUrl("action=edit")
    link = link:gsub(originalTitle, title)
    link = link:gsub(' ', '_')
    link = string.format("<span class='plainlinks'>[%s '''?''' (edit)]</span>", link)

    return link
end

local function getCurrency(currency, i, default)
    local currencyType = type(currency);
    if currencyType == 'string' then
        return currency
    elseif currencyType == 'table' then
        return currency[i] or default
    else
        return default
    end
end

local function processSellPrice(item, currency, historic, editbtn)
    -- sellValue
    local smwSellPrice = item['store_sell_price']
    if smwSellPrice == nil then
        local sellValue = editbtn
        local sellSortValue = -2
        local sellTtl = nil
        return sellValue, sellSortValue, sellTtl
    end

    local sellPrice = mw.text.split(smwSellPrice, '%s*;%s*')
    if #sellPrice == 1 then
        local sellValue = string.lower(string.gsub(sellPrice[1], ',', ''))
        if sellValue == 'free' or sellValue == '0' or sellValue == 'sample' then
            sellValue = 'Free'
            local sellSortValue = 0
            local sellTtl = 'Free'
            return sellValue, sellSortValue, sellTtl
        elseif sellValue == 'n/a' or sellValue == 'not' then
            sellValue = 'N/A'
            local sellSortValue = -1
            local sellTtl = 'This shop does not sell the item'
            return sellValue, sellSortValue, sellTtl
        end
    end

    local values = {}
    local sortValues = {}
    local titles = {}
    for i, value in ipairs(sellPrice) do
        local sellNum = tonumber(value)
        if sellNum == nil then
            local sellValue = editbtn
            local sellSortValue = -2
            local sellTtl = nil
            return sellValue, sellSortValue, sellTtl
        end

        local sellCurrency = getCurrency(currency, i, editbtn)
        local sellValue
        local sortValue
        local title
        if item['is_pack'] then
            local packNum = tonumber(item['pack_amount'])
            local each = sellNum
            sellValue = commas(each)
            sortValue = each
            title = 'Pack of ' .. commas(packNum) .. ' costs ' .. commas(sellNum) .. ' ' .. sellCurrency
        else
            sellValue = commas(sellNum)
            sortValue = sellNum
            title = commas(sellNum) .. ' ' .. sellCurrency
        end

        local currencyImg = currencyImage(sellCurrency, sortValue) or ''
        if (params.has_content(currencyImg)) then
            local currLink = sellCurrency:gsub("^%l", string.upper)
            currencyImg = string.format('<span class="inventory-image">[[File:%s|x22px|link=%s]]</span>', currencyImg, currLink)
            sellValue = sellValue .. ' ' .. currencyImg
        else
            sellValue = sellValue .. ' ' .. sellCurrency
        end

        if historic then
            sortValue = sortValue * 1000
        end

        table.insert(values, sellValue)
        table.insert(sortValues, sortValue)
        table.insert(titles, title)
    end

    local sellValue = mw.text.listToText(values, '; ', '; and ')
    local sellSortValue = table.concat(sortValues, ";")
    local sellTtl = mw.text.listToText(titles, '; ', '; and ')

    return sellValue, sellSortValue, sellTtl
end

local function processBuyPrice(item, currency, historic, editbtn)
    -- buyValue
    local smwBuyPrice = item['store_buy_price']
    if smwBuyPrice == nil then
        local buyValue = editbtn
        local buySortValue = -2
        local buyTtl = nil
        return buyValue, buySortValue, buyTtl
    end

    local buyPrice = mw.text.split(smwBuyPrice, '%s*;%s*')
    if #buyPrice == 1 then
        local buyValue = string.lower(string.gsub(buyPrice[1], ',', ''))
        if buyValue == 'n/a' or buyValue == 'not' then
            buyValue = 'N/A'
            local buySortValue = -1
            local buyTtl = 'The item cannot be sold to this shop'
            return buyValue, buySortValue, buyTtl
        end
    end

    local values = {}
    local sortValues = {}
    local titles = {}
    for i, value in ipairs(buyPrice) do
        local buyNum = tonumber(value)
        if buyNum == nil then
            local buyValue = editbtn
            local buySortValue = -2
            local buyTtl = nil
            return buyValue, buySortValue, buyTtl
        end

        local buyCurrency = getCurrency(currency, i, editbtn)
        local buyValue = commas(buyNum)
        local sortValue = buyNum
        local title = commas(buyNum) .. ' ' .. buyCurrency

        local currencyImg = currencyImage(buyCurrency, sortValue) or ''
        if (params.has_content(currencyImg)) then
            local currLink = buyCurrency:gsub("^%l", string.upper)
            currencyImg = string.format('<span class="inventory-image">[[File:%s|x22px|link=%s]]</span>', currencyImg, currLink)
            buyValue = buyValue .. ' ' .. currencyImg
        else
            buyValue = buyValue .. ' ' .. buyCurrency
        end

        if historic then
            sortValue = sortValue * 1000
        end

        table.insert(values, buyValue)
        table.insert(sortValues, sortValue)
        table.insert(titles, title)
    end

    local buyValue = mw.text.listToText(values, '; ', '; and ')
    local buySortValue = table.concat(sortValues, ";")
    local buyTtl = mw.text.listToText(titles, '; ', '; and ')

    return buyValue, buySortValue, buyTtl
end

local function processData(item, sellerDisp, editbtn)
    -- location
    local location = item['store_location'] or editbtn
    if type(location) == 'table' and #location > 0 then
        location = table.concat(location, ', ')
    elseif type(location) == 'table' then
        location = editbtn
    end

	-- Historical?
	local historic = false
	if item['is_historical'] then
		historic = true
	end

    -- members only?
    local members = item['is_members_only']
    if type(members) == 'table' then
        -- contains yes and no
        local hasYes, hasNo = false, false
        for _, value in ipairs(members) do
            value = yesNo(value)
            if value == true then
                hasYes = true
            elseif value == false then
                hasNo = true
            end
        end
        if hasYes and hasNo then
            members = f2pIcon .. "/" .. p2pIcon
        elseif hasYes then
            members = p2pIcon
        elseif hasNo then
            members = f2pIcon
        else
            members = editbtn
        end
    elseif yesNo(members) == true then
        members = p2pIcon
    elseif yesNo(members) == false then
        members = f2pIcon
        -- Unsupported type for yesNo, default to editbtn
    else
        members = editbtn
    end

    -- base amount in stock
    local stock = item['store_stock'] or ''
    local stockSortValue = 0
    local stockTtl = ''
    stock = string.lower(string.gsub(stock, ',', ''))
    if item['store_stock_infinite'] then
        if item['is_pack'] then
            stockTtl = '<span style="font-size:120%;">∞</span>'
        else
            stockTtl = 'Infinite available'
        end
        stock = '<span style="font-size:120%;">∞</span>'
        if historic then
            stockSortValue = -10e99
        else
            stockSortValue = 10e99
        end
    elseif stock == 'n/a' then
        stockSortValue = 10e99
        stockTtl = 'No stock available'
        stock = 'N/A'
    else
        local stockNum = tonumber(stock)
        if stockNum then
            if item['is_pack'] then
                local packNum = tonumber(item['pack_amount'])
                local total = stockNum
                stockSortValue = total
                stockTtl = commas(stockNum) .. ' packs of ' .. commas(packNum)
                stock = commas(total)
            else
                stockSortValue = stockNum
                stockTtl = commas(stockNum)
                stock = commas(stockNum)
            end
            if historic then
                stockSortValue = stockSortValue * -1
            end
        else
            stock = editbtn -- If stock can't be converted to a number it will default to the edit button
        end
    end

    local currency = item['store_currency']
    local currencyType = type(currency)
    if currencyType == 'string' and params.is_empty(currency) or
        currencyType == 'table' and params.table_is_empty(currency) or
        currency == nil then
        currency = editbtn
    end

    local sellValue, sellSortValue, sellTtl = processSellPrice(item, currency, historic, editbtn)

    local buyValue, buySortValue, buyTtl = processBuyPrice(item, currency, historic, editbtn)

    return {
        seller = sellerDisp,
        location = location,
        members = members,
        stock = stock,
        stockTitle = stockTtl,
        stockSortValue = stockSortValue,
        sellValue = sellValue,
        sellTitle = sellTtl,
        sellSortValue = sellSortValue,
        buyValue = buyValue,
        buyTitle = buyTtl,
        buySortValue = buySortValue,
        historic = historic
    }
end

local function printLine(item, soldby, itemIsMembers)
    local seller = '[[' .. soldby .. ']]'

    local sellerDisp = seller
    local soldbyVariant = soldby
    local soldbyVariantPos = soldby:find('#')
    if soldbyVariantPos ~= nil then
        soldbyVariant = soldby:sub(0, soldbyVariantPos - 1)
        local soldbyTag = soldby:sub(soldbyVariantPos + 1):gsub('_', ' ')
        sellerDisp = "[[" .. soldby .. "|" .. soldbyVariant .. " ''<small>" .. soldbyTag .. "''</small>]]"
    end
    if item['is_pack'] then
        sellerDisp = sellerDisp .. packIcon
    end

    local editbtn = editbutton(soldbyVariant)

	local members = {}
    -- Retrieve shop info
	
	local smwMembers;
	if (itemIsMembers or item['is_members_only']) then
		-- Members only when any source is members only
		smwMembers = true
	elseif (item['is_members_only'] ~= nil) then
		smwMembers = item['is_members_only']
	end

    if type(smwMembers) == 'string' or type(smwMembers) == 'boolean' then
        table.insert(members, smwMembers)
    elseif type(smwMembers) == 'table' then
        for _, v in ipairs(smwMembers) do
            table.insert(members, v)
        end
    end
    if #members == 1 then
        item['is_members_only'] = members[1]
    else
        item['is_members_only'] = members
    end

    -- Process the item and add it to the final data table
    return processData(item, sellerDisp, editbtn)
end

function p.makeTable(item, shops, historical)
    local restbl = mw.html.create('table')
    if historical then
        restbl:addClass('wikitable sortable autosort=1-a storeloc-hist align-right-3 align-right-4 align-right-5 align-center-6 sticky-header')
    else
        restbl:addClass('wikitable sortable autosort=1-a align-right-3 align-right-4 align-right-5 align-center-6 sticky-header')
    end
    restbl:tag('tr')
        :tag('th'):wikitext('Seller'):done()
        :tag('th'):wikitext('Location'):done()
        :tag('th'):wikitext('Number<br />in stock'):attr('data-sort-type', 'number'):done()
        :tag('th'):wikitext('Price<br/>sold at'):attr('data-sort-type', 'number'):done()
        :tag('th'):wikitext('Price<br/>bought at'):attr('data-sort-type', 'number'):done()
        :tag('th'):wikitext('Members'):done()
        :done()

    -- Create the rows for the output table
    local hasHistoric = false
    for _, shop in ipairs(shops) do
        local row = restbl:tag('tr')
        if shop.historic then
            hasHistoric = true
            local seller = shop.seller .. '<span title="Was previously sold by" style="cursor:help;"><small><b> †</b></small></span>'
            row:addClass('store-hist')
                :tag('td'):wikitext(seller):done()
        else
            row:tag('td'):wikitext(shop.seller):done()
        end
        row:tag('td'):wikitext(shop.location):done()
            :td {
                css = {
                    cursor = 'help',
                },
                class = shop.stock == 'N/A' and 'table-na' or nil,
                attr = {
                    ['data-sort-value'] = shop.stockSortValue,
                    ['title'] = shop.stockTitle
                },
                wikitext = shop.stock,
            }:done()
            :td {
                css = {
                    cursor = 'help',
                },
                class = shop.sellValue == 'N/A' and 'table-na' or nil,
                attr = {
                    ['data-sort-value'] = shop.sellSortValue,
                    ['title'] = shop.sellTitle
                },
                wikitext = shop.sellValue,
            }:done()
            :td {
                css = {
                    cursor = 'help',
                },
                class = shop.buyValue == 'N/A' and 'table-na' or nil,
                attr = {
                    ['data-sort-value'] = shop.buySortValue,
                    ['title'] = shop.buyTitle
                },
                wikitext = shop.buyValue,
            }:done()
            :tag('td'):wikitext(shop.members):done()
            :done()
    end

    if hasHistoric then
        local caption = '<small>† Denotes discontinued or seasonal shops that stocked [[' .. item .. ']]. For help, see [[Template:Shop locations list/FAQ|the FAQ]].</small>'
        restbl:tag('caption')
            :css('caption-side', 'bottom')
            :wikitext(caption)
            :done()
    end

    return restbl
end

function p.main(frame)
    local args = frame:getParent().args
    local item = args[1] and mw.text.trim(args[1]) or mw.title.getCurrentTitle().text
    mw.log(string.format('Searching for shops that sell: %s', item))

    local historical = yesNo(args.historical or args.Historical or args[2]) or false

    local pageRequest = {
        limit = args.limit or 100,
        sort = args.sort,
        order = args.order,
        onlypacks = yesNo(args.onlypacks) or false
    }

    local cleanedName = item
    local dropVers
    local hasvers = false
    if item then
        item = mw.ustring.gsub(item, '&#39;', "'")
        if item:match('%#') then
            cleanedName, dropVers = mw.ustring.match(item, '^(.-)%#([%w%s%(%)]+)$')
            hasvers = true
        end
        if dropVers ~= nil and dropVers ~= '' then
            item = cleanedName .. '#' .. dropVers
        end
    else
        item = mw.title.getCurrentTitle().text
		cleanedName = item
    end

    local verscount = 0
    if args.versions then
        local versionsnum = tonumber(args.versions)
        if versionsnum then
            verscount = math.floor(versionsnum)
        end
    end

    -- Create the header of the output
    local headerText = ""
    if historical then
        headerText = "<div class=\"seealso\">Note: As this item is no longer sold, this is a list of shops that previously sold it.</div>"
    end

    if verscount == 0 then
        local shops = p.getShops(item, pageRequest, historical)
        if #shops == 0 then
            return ":''Failed to find shops with that item - ensure it is spelled correctly. (ERR: no results from Bucket)''[[Category:Empty shop lists]]"
        else
            local restbl = p.makeTable(cleanedName, shops, historical)
            return headerText .. tostring(restbl)
        end
    end

    local vers, res, emptyvers, rescount = 1, {}, {}, 0
    while vers <= verscount do
        local versname = cleanedName .. ' (' .. vers .. ')'
        local shops = p.getShops(versname, pageRequest, historical)
        if #shops == 0 then
            table.insert(emptyvers, versname)
        else
            if args.headers and params.has_content(args.headers) then
                if string.lower(args.headers) == 'potion' or string.lower(args.headers) == 'potions' then
                    table.insert(res, string.format('===%s dose===', vers))
                else
                    table.insert(res, string.format('===' .. args.headers .. '===', vers))
                end
            else
                table.insert(res, '===' .. versname .. '===')
            end
            local verres = p.makeTable(versname, shops, historical)
            table.insert(res, tostring(verres))
            rescount = rescount + 1
        end
        vers = vers + 1
    end

    if rescount == 0 then
        return ":''Failed to find shops for that item and versions - ensure it is spelled correctly and version count is correct. (ERR: no results from SMW)''[[Category:Empty shop lists]]"
    end

    if #emptyvers > 0 then
        table.insert(res, 1, '')
        local str = string.format("The following versions have no shops: %s. This, and the following lists are auto-generated.", table.concat(emptyvers, ', '))
        table.insert(res, 1, str)
    end

    return headerText .. table.concat(res, '\n')
end

function p.getShops(itemName, pageRequest, historical)
    mw.log('Querying for item info for ' .. itemName)

    local itemIsMembers = false
    local itemData = bucket('infobox_item')
    	.select('is_members_only')
    	.where('page_name', itemName)
    	.run()

    if itemData and #itemData > 0 then
        itemIsMembers = itemData[1]['is_members_only'] == true
    end
    mw.log('Found that item membership is: ' .. tostring(itemIsMembers))

	local b = bucket('storeline')
		.select(
			'page_name_sub',
			'page_name',
			'sold_item',
			'pack_of',
			'is_members_only',
			'store_stock',
			'store_stock_infinite',
			'store_sell_price',
			'store_buy_price',
			'store_currency',
			'store_location',
			'is_historical'
		)
		.where(bucket.Or({'sold_item', itemName}, {'pack_of', itemName}))
		.orderBy('page_name_sub', 'asc')
	
	if historical then
		b.where('is_historical', true)
	end
	
	local data = b.run()

    if data == nil and historical then
        error('The item "' .. itemName .. '" was never sold in any shop, please check for typos[[Category:Empty shop lists]]', 0)
    elseif data == nil then
        error('The item "' .. itemName .. '" is not, and was never, sold in any shop, please check for typos[[Category:Empty shop lists]]', 0)
    end
    
    local combinedData = {}

    local shops = {}
    -- Loop over array of subobjects (items sold by shops)
    for _, item in pairs(data) do
        local storeLine = printLine(item, item.page_name_sub, itemIsMembers)
        table.insert(shops, storeLine)
    end

    return shops
end

return p
-- </nowiki>