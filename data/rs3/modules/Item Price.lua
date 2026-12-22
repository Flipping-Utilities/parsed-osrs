-- <nowiki>

local p = {}

local commas_strip = require('Module:Addcommas')._strip
local geprice = require('Module:Exchange')._price

function p.item_value(item, selection)
    local item_obj = string.gsub(item, ' %((%d+)%)$', '#(%1)')
    local data = bucket('infobox_item')
    	.select(selection)
    	.where('page_name_sub', item_obj)
    	.limit(1)
    	.run()
    local item_val
    if res and res[1] then
        item_val = res[1][selection]
    end
    if not item_val then
        error('No ' .. selection .. ' could be found for: ' .. item)
    end

    local price
    if tonumber(item_val) then
        price = tonumber(item_val)
    else
        price = mw.getCurrentFrame():preprocess("{{#expr: " .. item_val .. " }}")
        if tonumber(price) then
            price = math.floor(price * 100 + 0.5) / 100
        else
            error('Error preprocessing ' .. selection .. ': ' .. item_val)
        end
    end

    return price
end

function p.high_alch(item)
    return p.item_value(item, "high_alchemy_value")
end

function p.item_static_value(item)
    return p.item_value(item, "value")
end

local compcost, calcval, dungprice
function p.cal_price(item, price_txt, default)
    price_txt = price_txt or 'gemw'
    local method = price_txt:lower()

    if method == "no" then
        -- no = no price provided
        return default

    elseif method == 'gemw' then
        -- gemw = use exchange price
        local found, price = pcall(geprice, item)
        if found then
            return price
        else
            return default
        end

    elseif method == 'mat' or method == 'comp' then
        -- use (invention) material costs
        if not compcost then
            compcost = require('Module:Component costs')._main
        end
        local temp_cost = compcost(item)
        if temp_cost and temp_cost.price ~= nil then
            return math.floor(temp_cost.price + 0.5)
        else
            return default
        end

    elseif method == 'calcvalue' then
        -- use calcvalue from infobox
        if not calcval then
            calcval = require('Module:Calcvalue')._get
        end
        local found, temp_cost = pcall(calcval, item, false)
        if found then
            return temp_cost
        else
            return default
        end

    elseif method == 'dung' or method == 'dungeoneering' or method == 'daemonheim' then
        -- use value from smuggler
        if not dungprice then
            dungprice = require('Module:Smuggler price')._price
        end
        local found, temp_cost = pcall(dungprice, item, false)
        if found then
            return tonumber(temp_cost)
        else
            return default
        end

    elseif method == 'highalch' then
        -- use value sold to store
        local found, temp_cost = pcall(p.high_alch, item)
        if found then
            return math.max(math.floor(temp_cost), 1)
        else
            return default
        end

    elseif method == 'sold' then
        -- use value sold to store
        local found, temp_cost = pcall(p.item_static_value, item)
        if found then
            return math.max(math.floor(temp_cost * 0.3), 1)
        else
            return default
        end

    elseif method == 'store' then
        -- use value sold to store
        local found, temp_cost = pcall(p.item_static_value, item)
        if found then
            return temp_cost
        else
            return default
        end
    end

    -- parseable as number = use that
    local price_num = tonumber(commas_strip(price_txt), 10)
    if price_num then
        return price_num
    end

    -- Some untradables have a distinct market price
    -- because of their materials
    -- The template {{GETotal}} will help here
    -- Look for template call
    if price_txt:find('{{.*}}') then
        return mw.getCurrentFrame():preprocess(price_txt)
    else
        -- everything else
        -- use N/A for display and 0 for calculations
        return default
    end
end

return p