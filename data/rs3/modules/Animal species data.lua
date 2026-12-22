-- <nowiki>
local libraryUtil = require( 'libraryUtil' )
local speciesData = mw.loadData( 'Module:Animal species data/data' )
local p = {}

local defaultValues = {
    level = 0,
    pen = '',
    food = '',
    breeding = 0,
    breedingtime = 0,
    breedingunit = 'minutes',
    breedingtimeunit = 'minutes',
    breedingchancepercentage = 0,
    childtime = 0,
    childtimeunit = 'minutes',
    adolescenttime = 0,
    adolescenttimeunit = 'minutes',
    adulttime = 0,
    adulttimeunit = 'minutes',
    eldertime = 0,
    eldertimeunit = 'minutes',
    childxp = 0,
    adolescentxp = 0,
    adultxp = 0,
    elderxp = 0,
    beans = 0,
    eggbeans = 'no',
    egg = false,
    buyer = '',
    buyeralttxt = '',
    muck = 'no'
}

local numberFormatTypes = {
    breeding = 'breedingtime',
    breedingtime = 'breedingtime',
    childtime = 'childtime',
    adolescenttime = 'adolescenttime',
    adulttime = 'adulttime',
    eldertime = 'eldertime'
}

local stringFormatTypes = {
    breedingunit = 'breedingtime',
    breedingtimeunit = 'breedingtime',
    childtimeunit = 'childtime',
    adolescenttimeunit = 'adolescenttime',
    adulttimeunit = 'adulttime',
    eldertimeunit = 'eldertime'
}

local function formatTime( dataType, species )
    if numberFormatTypes[ dataType ] then
        local value = species[ numberFormatTypes[ dataType ] ]
        if not value then
            return nil
        elseif value < 120 then
            return value
        else
            return math.floor( value/0.6 + 0.5 ) / 100 -- minutes => hours with two decimals
        end
    elseif stringFormatTypes[ dataType ] then
        local value = species[ stringFormatTypes[ dataType ] ]
        if not value then
            return nil
        elseif value < 120 then
            return 'minutes'
        else
            return 'hours'
        end
    end

    return nil
end

function p.giveinfo( frame )
    local args = frame:getParent().args
    local species = string.lower( args.species or '' )
    local param = string.lower( args.param or '' )

    return p._giveInfo( species, param )
end

local error_string_1 = "bad argument #2 to 'Module:Animal_species_data._giveInfo' (data type '%s' not supported)"
local error_string_2 = "bad argument #1 to 'Module:Animal_species_data._giveInfo' (species '%s' not supported)"

function p._giveInfo( speciesName, dataType )
    libraryUtil.checkType( 'Module:Animal_species_data._giveInfo', 1, speciesName, 'string' )
    libraryUtil.checkType( 'Module:Animal_species_data._giveInfo', 2, dataType, 'string' )

    local species = speciesData[ speciesName ]

    if species then
        local redirects = {
            eggbeans = species.egg and 'yes' or 'no',
            buyeralttxt = species.buyer
        }

        return formatTime( dataType, species ) or
            species[ dataType ] or
            redirects[ dataType ] or
            defaultValues[ dataType ] or
            error( string.format( error_string_1, dataType ), 2 )
    else
        return error( string.format( error_string_2, speciesName ), 2 )
    end
end

return p
-- </nowiki>