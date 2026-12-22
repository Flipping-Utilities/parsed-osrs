-- <nowiki>
require( 'Module:Mw.html extension' )
local geData = mw.loadJsonData('Module:GEPrices/data.json')
local opairs = require( 'Module:TableTools' ).opairs
local currency = require( 'module:Currency' )._amount

local p = {}

local elementalRunes = {
    ['Air rune'] = true,
    ['Water rune'] = true,
    ['Earth rune'] = true,
    ['Fire rune'] = true,
}

local recipes = {
    ['Opal bakriminel bolts (e)'] = {
        { 'Opal bolt tips', 10 },
        { 'Blood rune', 1 },
        { 'Cosmic rune', 1 },
        { 'Air rune', 2 }
    },
    ['Jade bakriminel bolts (e)'] = {
        { 'Jade bolt tips', 10 },
        { 'Blood rune', 1 },
        { 'Cosmic rune', 1 },
        { 'Earth rune', 2 }
    },
    ['Pearl bakriminel bolts (e)'] = {
        { 'Pearl bolt tips', 10 },
        { 'Blood rune', 1 },
        { 'Cosmic rune', 1 },
        { 'Water rune', 2 }
    },
    ['Red topaz bakriminel bolts (e)'] = {
        { 'Topaz bolt tips', 10 },
        { 'Blood rune', 1 },
        { 'Cosmic rune', 1 },
        { 'Fire rune', 2 }
    },
    ['Sapphire bakriminel bolts (e)'] = {
        { 'Sapphire bolt tips', 10 },
        { 'Blood rune', 1 },
        { 'Cosmic rune', 1 },
        { 'Water rune', 1 },
        { 'Mind rune', 1 }
    },
    ['Emerald bakriminel bolts (e)'] = {
        { 'Emerald bolt tips', 10 },
        { 'Blood rune', 1 },
        { 'Cosmic rune', 1 },
        { 'Nature rune', 1 },
        { 'Air rune', 3 }
    },
    ['Ruby bakriminel bolts (e)'] = {
        { 'Ruby bolt tips', 10 },
        { 'Blood rune', 2 },
        { 'Cosmic rune', 1 },
        { 'Fire rune', 5 }
    },
    ['Diamond bakriminel bolts (e)'] = {
        { 'Diamond bolt tips', 10 },
        { 'Blood rune', 1 },
        { 'Cosmic rune', 1 },
        { 'Law rune', 2 },
        { 'Earth rune', 10 }
    },
    ['Dragonstone bakriminel bolts (e)'] = {
        { 'Dragonstone bolt tips', 10 },
        { 'Blood rune', 1 },
        { 'Cosmic rune', 1 },
        { 'Soul rune', 1 },
        { 'Earth rune', 15 }
    },
    ['Onyx bakriminel bolts (e)'] = {
        { 'Onyx bolt tips', 10 },
        { 'Blood rune', 1 },
        { 'Cosmic rune', 1 },
        { 'Death rune', 1 },
        { 'Fire rune', 20 }
    },
    ['Hydrix bakriminel bolts (e)'] = {
        { 'Hydrix bolt tips', 10 },
        { 'Blood rune', 1 },
        { 'Cosmic rune', 1 },
        { 'Death rune', 1 },
        { 'Fire rune', 20 }
    }
}

local function coins( amount )
    return currency( amount, 'coins' )
end

function p.main()
    local boltTipPrice = 2000 -- for 10 tips

    local res = mw.html.create( 'table' ):addClass( 'wikitable sortable' )
    res:tr()
        :th( 'Item' )
        :th{ 'Materials', class='unsortable' }
        :th( 'Profit' )
        :th( 'Profit <small>(using elemental staves)</small>' )
        :th( 'Profit <small>(unenchanted)</small>' )
    :tr()
        :td{ '[[File:Bakriminel bolts.png]] [[Bakriminel bolts]] &times; 10', attr={ ['data-sort-value']='Bakriminel bolts' } }
        :td( '[[File:Bakriminel bolt tips.png]] [[Bakriminel bolt tips]] &times; 10' )
        :td( coins( geData['Bakriminel bolts'] * 10 - boltTipPrice ) )
        :na()
        :na()

    for bolt, recipe in opairs( recipes ) do
        local cost = boltTipPrice
        local costNoElemental = boltTipPrice
        local costUnenchanted = boltTipPrice
        local materials = { '[[File:Bakriminel bolt tips.png]] [[Bakriminel bolt tips]] &times; 10<br>' }

        for _, mat in ipairs( recipe ) do
            local item = mat[1]
            local amount = mat[2]
            cost = cost + geData[item] * amount

            if not elementalRunes[item] then
                costNoElemental = costNoElemental + geData[item] * amount
            end

            if item:find( 'rune' ) then
                table.insert( materials, string.format( '<sup>%d</sup>[[File:%s.png|25px|link=%s]]&nbsp;', amount, item, item ) )
            else
                costUnenchanted = costUnenchanted + geData[item] * 10
                table.insert( materials, string.format( '[[File:%s.png]] [[%s]] &times; %d<br>', item, item, amount ) )
            end
        end

        local profit = geData[bolt] * 10 - cost
        local profitNoElemental = geData[bolt] * 10 - costNoElemental
        local profitUnenchanted = geData[bolt:gsub( ' %(e%)', '' )] * 10 - costUnenchanted

        res:tr()
            :td{ string.format( '[[File:%s.png]] [[%s]] &times; 10', bolt, bolt ), attr={ ['data-sort-value']=bolt } }
            :td( table.concat( materials ) )
            :td( coins( profit ) )
            :td( coins( profitNoElemental ) )
            :td( coins( profitUnenchanted ) )
    end

    return res
end

return p
-- </nowiki>