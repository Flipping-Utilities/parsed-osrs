-- <nowiki>
local arr = require ('Module:Array')
local prob = require ('Module:Probability')
local tt = require ('Module:TableTools')
local yn = require ('Module:Yesno')
local spairs = tt.spairs
local opairs = tt.opairs

local floor = math.floor
local ceil = math.ceil
local min = math.min
local max = math.max

local handlers = {}

local function testHandler( args )
    local settings = require ('Module:Collection log calculator/Boss/Data').collectionData
    args.colData = settings[args.colName]
    args.type = 'Boss'
    handlers.default = require 'Module:Collection log calculator'.defaultHandler

    for k, v in pairs( settings[args.colName].drops ) do
        local dropName = v
        if type( k ) == 'string' then
            dropName = k
        end
        if args[dropName] == nil then
            args[dropName] = false
        end
    end
    mw.log( handlers[settings[args.colName].handler]( args ) )
end

function handlers.amascut( args )
    local chanceArrays = arr{}
    local colData = args.colData
    local enrage = args['Enrage']
    
    -- structure to contain rates for each type of drop 
    local enrageData = {
    	book = 1,
		pet = enrage=='Normal' and 1/500 or 1/300,
    }

	-- define rates for each group, from the enrage
    if enrage == 'Normal' then
    	enrageData.weapon = 1/(600*8)
    	enrageData.armour = 1/(600*20/3)
    	enrageData.shard = nil
    	enrageData.nexus = 1/(750)
    	args.colData.genRange = 50000
    elseif enrage == '100%' then
    	enrageData.weapon = 1/(70*8)
    	enrageData.armour = 1/(70*20/3)
    	enrageData.shard = 1/(280)
    	enrageData.nexus = 1/(280)
    	args.colData.genRange = 10000
    elseif enrage == '500%' then
    	enrageData.weapon = 1/(60*8)
    	enrageData.armour = 1/(60*20/3)
    	enrageData.shard = 1/(240)
    	enrageData.nexus = 1/(240)
    	args.colData.genRange = 10000
    elseif enrage == '750%' then
    	enrageData.weapon = 1/(50*8)
    	enrageData.armour = 1/(50*20/3)
    	enrageData.shard = 1/(200)
    	enrageData.nexus = 1/(200)
    	args.colData.genRange = 10000
    elseif enrage == '1000%' then
    	enrageData.weapon = 1/(35*8)
    	enrageData.armour = 1/(35*20/3)
    	enrageData.shard = 1/(140)
    	enrageData.nexus = 1/(140)
    	args.colData.genRange = 10000
    elseif enrage == '2000%+' then
    	enrageData.weapon = 1/(25*8)
    	enrageData.armour = 1/(25*20/3)
    	enrageData.shard = 1/(100)
    	enrageData.nexus = 1/(100)
    	args.colData.genRange = 10000
    else
    	enrageData = nil
    end
    	
	for item,data in spairs( colData.drops ) do
    	if data.droptype == 'pet' then
    	    data.droprate = enrageData.pet
    	    data.threshold = 100
    	else
    	    data.droprate = enrageData[data.droptype]
    	end
	end
    
    return handlers.default( args, chanceArrays )
end

function handlers.arraxi( args )
    local chanceArrays = arr{}
    local legDropRate = 1/40
    local fangDropRate = 1/480
    local webDropRate = 1/480
    local eyeDropRate = 1/480
    local basePetDroprate = 1/500 
    local legsNeeded =
          (args['Spider leg top'] == false and 1 or 0)
        + (args['Spider leg middle'] == false and 1 or 0)
        + (args['Spider leg bottom'] == false and 1 or 0)

    if args['Group size'] == 'Duo' then
        legDropRate = 1/70
        fangDropRate = 1/800
        webDropRate = 1/800
        eyeDropRate = 1/800
    end

    if args['Arraxor style'] == 'Melee' then fangDropRate = 2 * fangDropRate end
    if args['Arraxor style'] == 'Ranged' then webDropRate = 2 * webDropRate end
    if args['Arraxor style'] == 'Magic' then eyeDropRate = 2 * eyeDropRate end

    if legsNeeded > 0 then
        table.insert( chanceArrays, prob.multiDropCountArr( legDropRate, legsNeeded, args.colData.genRange ) )
    end

    if args['Araxxi\'s fang'] == false then
        table.insert( chanceArrays, prob.noThresholdArr( fangDropRate, args.colData.genRange ) )
    end
    if args['Araxxi\'s web'] == false then
        table.insert( chanceArrays, prob.noThresholdArr( webDropRate, args.colData.genRange ) )
    end
    if args['Araxxi\'s eye'] == false then
        table.insert( chanceArrays, prob.noThresholdArr( eyeDropRate, args.colData.genRange ) )
    end
    
    local nPets = 
          (args['Araxyte pet'] == true and 1 or 0)
        + (args['Barry'] == true and 1 or 0)
        + (args['Mallory'] == true and 1 or 0)
        
    if args['Araxyte pet']==false and args['Barry']==true  then
       	return "Error: Barry cannot be received before the base araxyte pet"
    elseif args['Barry']==false and args['Mallory']==true then
       	return "Error: Mallory cannot be received before Barry"
    end

    if nPets == 0 then
        table.insert( chanceArrays, prob.dependentDropsArr( { basePetDroprate, {d=1/500, t=200}, {d=1/500, t=200} }, args.currentKc, args.colData.genRange ) )
    elseif nPets == 1 then
        table.insert( chanceArrays, prob.dependentDropsArr( { {d=1/500, t=200}, {d=1/500, t=200} }, args.currentKc, args.colData.genRange ) )
    elseif nPets == 2 then
        table.insert( chanceArrays, prob.withThresholdArr( 1/500, 200, args.currentKc, args.colData.genRange ) )
    end

    if args['Araxyte pheromone'] == false then
        local pheromoneArr = arr{ [0]=1 }
        local rc = tonumber( args['Reset enrage after every n kills'] )

        for k = 1, args.colData.genRange do
            pheromoneArr[k] = pheromoneArr[k - 1] * (1 - 1 / (50 - min( (k - 1) % rc, 15 )))
        end

        table.insert( chanceArrays, 1 - pheromoneArr )
    end

    return handlers.default( args, chanceArrays )
end

-- testHandler{colName='Araxxi', currentKc=0, ['Araxyte pets']='0', ['Enrage gained during phase 4']=0, ['Reset enrage after every n kills']=1,
-- ['Arraxor style']='Melee' }

function handlers.barrows( args )
    local chanceArrays = arr{}
    local nBrothersKilled =
          (args['Kill Ahrim the Blighted?'] == true and 1 or 0)
        + (args['Kill Akrisae the Doomed?'] == true and 1 or 0)
        + (args['Kill Dharok the Wretched?'] == true and 1 or 0)
        + (args['Kill Guthan the Infested?'] == true and 1 or 0)
        + (args['Kill Karil the Tainted?'] == true and 1 or 0)
        + (args['Kill Torag the Corrupted?'] == true and 1 or 0)
        + (args['Kill Verac the Defiled?'] == true and 1 or 0)
    local rewardRolls = min( nBrothersKilled + 1, 7 )
    local linzaChance = args['Kill Linza the Disgraced?'] == true and (1/96) or 0
    local anyBarrowsEquipmentChance = nBrothersKilled > 0 and ((1 - linzaChance) * 1 / max( 450 - 58 * nBrothersKilled, 73 )) or 0
    local brotherBarrowsEquipmentChance = anyBarrowsEquipmentChance / nBrothersKilled
    local barrowsTotemChance = (1 - anyBarrowsEquipmentChance) * 1 / (20 - nBrothersKilled)
    local corruptionSigilChance = min( (1 - barrowsTotemChance) * 1 / (50 * (7 - nBrothersKilled)), 1 )

    if args['Corruption sigil'] == false then
        table.insert( chanceArrays, prob.noThresholdArr( corruptionSigilChance, rewardRolls * args.colData.genRange ):take_every( rewardRolls ) )
    end

    local gearMap = {
        ['Kill Ahrim the Blighted?'] = {
            "Ahrim's hood",
            "Ahrim's robe top",
            "Ahrim's robe skirt",
            "Ahrim's staff",
            "Ahrim's wand",
            "Ahrim's book of magic",
        },
        ['Kill Akrisae the Doomed?'] = {
            "Akrisae's hood",
            "Akrisae's robe top",
            "Akrisae's robe skirt",
            "Akrisae's war mace",
        },
        ['Kill Dharok the Wretched?'] = {
            "Dharok's helm",
            "Dharok's platebody",
            "Dharok's platelegs",
            "Dharok's greataxe",
        },
        ['Kill Guthan the Infested?'] = {
            "Guthan's helm",
            "Guthan's platebody",
            "Guthan's chainskirt",
            "Guthan's warspear",
        },
        ['Kill Karil the Tainted?'] = {
            "Karil's coif",
            "Karil's top",
            "Karil's skirt",
            "Karil's crossbow",
            "Karil's pistol crossbow",
            "Karil's off-hand pistol crossbow",
        },
        ['Kill Torag the Corrupted?'] = {
            "Torag's helm",
            "Torag's platebody",
            "Torag's platelegs",
            "Torag's hammer",
        },
        ['Kill Verac the Defiled?'] = {
            "Verac's helm",
            "Verac's brassard",
            "Verac's plateskirt",
            "Verac's flail",
        },
        ['Kill Linza the Disgraced?'] = {
            "Linza's helm",
            "Linza's cuirass",
            "Linza's greaves",
            "Linza's hammer",
            "Linza's shield",
        }
    }

    for brother, gear in pairs( gearMap ) do
        if args[brother] == true then
            local specificGearChance = brotherBarrowsEquipmentChance / #gear
            local _rewardRolls = rewardRolls

            if brother == 'Kill Linza the Disgraced?' then
                specificGearChance = linzaChance / #gear
                _rewardRolls = 1
            end

            local missingGearCount = 0
            for _, item in ipairs( gear ) do
                if args[item] == false then
                    missingGearCount = missingGearCount + 1
                end
            end

            if missingGearCount > 0 then
                table.insert( chanceArrays,
                    prob.noThresholdArr( specificGearChance,  _rewardRolls * args.colData.genRange )
                        :take_every( _rewardRolls )^missingGearCount )
            end
        end
    end

    return handlers.default( args, chanceArrays )
end

function handlers.croesus( args )
    local chanceArrays = arr{}
    local genRange = args.colData.genRange
    local piles = tonumber( args['piles'] )
    local uniques = arr{
        'Croesus foultorch',
        'Croesus sporehammer',
        'Croesus spore sack',
        'Cryptbloom helm (incomplete)',
        'Cryptbloom top (incomplete)',
        'Cryptbloom bottoms (incomplete)',
        'Cryptbloom gloves (incomplete)',
        'Cryptbloom boots (incomplete)',
        'Scripture of Bik'
    }

    local droprate = 1/2500 -- unique droprate
    local droprateArmour = 1/3000 -- unique droprate
    local numArmoursNeeded = uniques:count( function(item) return string.find(item,'^Cryptbloom') and args[item] == false end )
    local numUniquesNeeded = uniques:count( function(item) return (not string.find(item,'^Cryptbloom')) and args[item] == false end )

    if numArmoursNeeded > 0 then
        table.insert( chanceArrays, (prob.noThresholdArr( droprateArmour, genRange * piles ):take_every( piles, piles ))^numArmoursNeeded )
    end
    if numUniquesNeeded > 0 then
        table.insert( chanceArrays, (prob.noThresholdArr( droprate, genRange * piles ):take_every( piles, piles ))^numUniquesNeeded )
    end

    return handlers.default( args, chanceArrays )
end

function handlers.kerapac( args )
    local chanceArrays = arr{}
    local genRange = args.colData.genRange
    local piles = tonumber( args['piles'] )
    local staffPieces = arr{
        'Fractured Armadyl symbol',
        'Fractured stabilisation gem',
        'Staff of Armadyl\'s fractured shaft',
    }
    local normalDrops = arr{
        'Greater Concentrated blast ability codex',
        'Kerapac\'s wrist wraps',
        'Scripture of Jas'
    }

    local petDroprate = 1/3000
    local normalDroprate = 1/768
    if args['Mode'] == 'Hard' then
        local staffPieceDroprate = 1/400 -- staff piece
        local nStaffPiecesNeeded = staffPieces:count( function(item) return args[item] == false end )
        if nStaffPiecesNeeded > 0 then
            table.insert( chanceArrays, prob.multiDropCountArr( staffPieceDroprate, nStaffPiecesNeeded, genRange * piles ):take_every( piles, piles ) )
        end

        petDroprate = 1/1500
        normalDroprate = 399/400 * 1/540
    end

    local nNormalDropsNeeded = normalDrops:count( function(item) return args[item] == false end )
    if nNormalDropsNeeded > 0 then
        table.insert( chanceArrays, (prob.noThresholdArr( normalDroprate, genRange * piles )^nNormalDropsNeeded):take_every( piles, piles ) )
    end

    if args['Kerry'] == false then
        table.insert( chanceArrays, prob.withThresholdArr( petDroprate, 500 * piles, args.currentKc * piles, genRange * piles ):take_every( piles, piles ) )
    end

    return handlers.default( args, chanceArrays )
end

-- testHandler{colName='Kerapac', currentKc=0, ['Mode']='Normal', piles=3, ['Kerapac\'s mask piece']=true, ['Scripture of Jas']=true, ['Kerapac\'s wrist wraps']=true }

function handlers.zuk( args )
    local chanceArrays = arr{}
    local genRange = args.colData.genRange
    local swordPieces = arr{
        'Obsidian blade',
        'Magma core',
        'Ancient hilt',
    }

    if args['Mode'] == 'Hard' then
        local swordPieceDroprate = 1/30 -- staff piece
        local nSwordPiecesNeeded = swordPieces:count( function(item) return args[item] == false end )
        if args['Checkpoints'] == 'Without' then
            swordPieceDroprate = 1/27
        end

        if nSwordPiecesNeeded > 0 then
            table.insert( chanceArrays, prob.multiDropCountArr( swordPieceDroprate, nSwordPiecesNeeded, genRange ) )
        end
    end

    return handlers.default( args, chanceArrays )
end

function handlers.rots( args )
    local chanceArrays = arr{}
    local nEnergyNeeded =
          (args['Verac the Bobbled'] == false and 250 or 0)
        + (args['Dharok the Bobbled'] == false and 250 or 0)
        + (args['Torag the Bobbled'] == false and 250 or 0)
        + (args['Guthan the Bobbled'] == false and 250 or 0)
        + (args['Karil the Bobbled'] == false and 250 or 0)
        + (args['Ahrim the Bobbled'] == false and 250 or 0)
        - tonumber( args['Malevolent energy'] )

    if nEnergyNeeded > 0 then
        local energyArr = arr{}

        for kc = 1, ceil( nEnergyNeeded / 2 ) - 1 do
            energyArr[kc] = 0
        end

        for kc = #energyArr + 1, nEnergyNeeded - 1 do
            energyArr[kc] = 1 - prob.binomialCDF( 1/2, kc, 0, nEnergyNeeded - kc - 1 )
        end

        for kc = #energyArr + 1,  args.colData.genRange do
            energyArr[kc] = 1
        end

        table.insert( chanceArrays, energyArr )
    end

    return handlers.default( args, chanceArrays )
end

-- testHandler{colName='Barrows: Rise of the Six', currentKc=0, ['Malevolent energy']=0 }

function handlers.dagannothKings( args )
    local chanceArrays = arr{}
    local genRange = args.colData.genRange

    if args["Dragon hatchet"] == false then
        table.insert( chanceArrays, prob.noThresholdArr( 1/128, genRange ) )
    end

    if args['Kill style'] == 'Always all three in a row' then
        local n128KingUniquedrops =
              (args["Seers' ring"] == false and 1 or 0)
            + (args["Berserker ring"] == false and 1 or 0)
            + (args["Warrior ring"] == false and 1 or 0)
            + (args["Archers' ring"] == false and 1 or 0)
            + (args["Mud battlestaff"] == false and 1 or 0)
            + (args["Seercull"] == false and 1 or 0)
        local nPetDrops =
              (args["Prime hatchling"] == false and 1 or 0)
            + (args["Rex hatchling"] == false and 1 or 0)
            + (args["Supreme hatchling"] == false and 1 or 0)

        local function stretch( t )
            local res = arr{}

            for i = 1, #t do
                res[i * 3 - 2] = t[i]
                res[i * 3 - 1] = t[i]
                res[i * 3]     = t[i]
            end

            return res
        end

        if n128KingUniquedrops > 0 then
            table.insert( chanceArrays, stretch( prob.noThresholdArr( 1/128, genRange / 3 )^n128KingUniquedrops ) )
        end

        if nPetDrops > 0 then
            table.insert( chanceArrays, stretch( prob.withThresholdArr( 1/1500, 300, args.currentKc, genRange / 3 )^nPetDrops ) )
        end
    else
        local killOrder = arr{
            { order=args['Dagannoth Prime'], items={ "Seers' ring", "Mud battlestaff" }, pet="Prime hatchling" },
            { order=args['Dagannoth Rex'], items={ "Berserker ring", "Warrior ring" }, pet="Rex hatchling" },
            { order=args['Dagannoth Supreme'], items={ "Archers' ring", "Seercull" }, pet="Supreme hatchling" },
        }
        table.sort( killOrder, function(lhs, rhs) return lhs.order < rhs.order end )
        local dropData = {}

        if #killOrder:unique( function(x) return x.order end ) < 3 then
            return "Error: You can't kill two or more Dagannoth kings at the same time"
        end

        for _, dagannoth in ipairs( killOrder ) do
            local items = {}
            for _, item in ipairs( dagannoth.items ) do
                if args[item] == false then
                    table.insert( items, 1/128 )
                end
            end
            if args[dagannoth.pet] == false then
                table.insert( items, {d=1/2500, t=1500} )
            end
            if #items > 0 then
                table.insert( dropData, items )
            end
        end

        if #dropData > 0 then
            table.insert( chanceArrays, prob.dependentDropsArr( dropData, args.currentKc, genRange ) )
        end
    end

    return handlers.default( args, chanceArrays )
end

function handlers.rexMatriarchs( args )
    local chanceArrays = arr{}
    local genRange = args.colData.genRange
	
	-- communal drops
    if args["Savage spear tip"] == false then
        table.insert( chanceArrays, prob.noThresholdArr( 1/450, genRange ) )
    end
    if args["Savage spear shaft"] == false then
        table.insert( chanceArrays, prob.noThresholdArr( 1/450, genRange ) )
    end
    if args["Savage spear cap"] == false then
        table.insert( chanceArrays, prob.noThresholdArr( 1/450, genRange ) )
    end
    if args["Savage plume"] == false then
        table.insert( chanceArrays, prob.noThresholdArr( 1/450, genRange ) )
    end
    if args["Heart of the Berserker"] == false then
        table.insert( chanceArrays, prob.noThresholdArr( 1/225, genRange ) )
    end

    if args['Kill style'] == 'Always all three in a row' then
        local n200MatriarchUniquedrops =
              (args["Heart of the Archer"] == false and 1 or 0)
            + (args["Heart of the Seer"] == false and 1 or 0)
            + (args["Heart of the Warrior"] == false and 1 or 0)
        local nPetDrops =
              (args["Corbi"] == false and 1 or 0)
            + (args["Bagra"] == false and 1 or 0)
            + (args["Pavo"] == false and 1 or 0)

        local function stretch( t )
            local res = arr{}

            for i = 1, #t do
                res[i * 3 - 2] = t[i]
                res[i * 3 - 1] = t[i]
                res[i * 3]     = t[i]
            end

            return res
        end

        if n200MatriarchUniquedrops > 0 then
            table.insert( chanceArrays, stretch( prob.noThresholdArr( 1/200, genRange / 3 )^n200MatriarchUniquedrops ) )
        end

        if nPetDrops > 0 then
            table.insert( chanceArrays, stretch( prob.withThresholdArr( 1/1200, 320, args.currentKc, genRange / 3 )^nPetDrops ) )
        end
    else
        local killOrder = arr{
            { order=args['Orikalka'], item="Heart of the Warrior", pet="Bagra" },
            { order=args['Rathis'], item="Heart of the Archer", pet="Corbi" },
            { order=args['Pthentraken'], item="Heart of the Seer", pet="Pavo" },
        }
        table.sort( killOrder, function(lhs, rhs) return lhs.order < rhs.order end )
        local dropData = {}

        if #killOrder:unique( function(x) return x.order end ) < 3 then
            return "Error: You can't kill two or more Rex Matriarchs at the same time"
        end

        for _, rex in ipairs( killOrder ) do
            local items = {}
            if args[rex.item] == false then
                table.insert( items, 1/200 )
            end
            if args[rex.pet] == false then
                table.insert( items, {d=1/2000, t=1000} )
            end
            if #items > 0 then
                table.insert( dropData, items )
            end
        end

        if #dropData > 0 then
            table.insert( chanceArrays, prob.dependentDropsArr( dropData, args.currentKc, genRange ) )
        end
    end

    return handlers.default( args, chanceArrays )
end

function handlers.eliteDungeons( args, chanceArrays )
    chanceArrays = chanceArrays or arr{}
    local bossSettings = args.colData

    for drop, data in spairs( bossSettings.drops ) do
        if args[drop] == false and data.droptype~='multidrop' then
            local groupSizeData = data[args['Group size']]

            if data.droprateIncreasePerKill then
                local loreBooKArr = arr{ [0]=1 }

                for kc = 1, (1 - groupSizeData.droprate) / data.droprateIncreasePerKill do
                    loreBooKArr[kc] = loreBooKArr[kc - 1] * (1 - (groupSizeData.droprate + (kc - 1) * data.droprateIncreasePerKill))
                end

                loreBooKArr = 1 - loreBooKArr
                for kc = #loreBooKArr + 1, bossSettings.genRange do
                    loreBooKArr[kc] = 1
                end

                table.insert( chanceArrays, loreBooKArr )
            elseif groupSizeData.threshold then
                table.insert( chanceArrays, prob.withThresholdArr( groupSizeData.droprate, groupSizeData.threshold, args.currentKc, bossSettings.genRange ) )
            else
                table.insert( chanceArrays, prob.noThresholdArr( groupSizeData.droprate, bossSettings.genRange ) )
            end
        end
    end

    return handlers.default( args, chanceArrays )
end

-- testHandler{colName='Dragonkin Laboratory', currentKc=0, ['Group size']='Trio'}

function handlers.ambassador( args )
    local chanceArrays = arr{}
    local nCrossbowPiecesNeeded =
          (args["Eldritch crossbow stock"] == false and 1 or 0)
        + (args["Eldritch crossbow limb"] == false and 1 or 0)
        + (args["Eldritch crossbow mechanism"] == false and 1 or 0)

    local droprate = 180/10000
    if args['Group size'] == 'Duo' then droprate = 90/10000 end
    if args['Group size'] == 'Trio' then droprate = 60/10000 end

    if nCrossbowPiecesNeeded > 0 then
        table.insert( chanceArrays, prob.multiDropCountArr( droprate, nCrossbowPiecesNeeded, args.colData.genRange ) )
    end

    return handlers.eliteDungeons( args, chanceArrays )
end

function handlers.gw1( args )
    local chanceArrays = arr{}
    local bossSettings = args.colData
    local nWarpriestNeeded = 0

    for k, v in pairs( args ) do
        if k:find( 'Warpriest' ) and v == false then
            nWarpriestNeeded = nWarpriestNeeded + 1
        end
    end

    if nWarpriestNeeded > 0 then
        table.insert( chanceArrays, prob.multiDropCountArr( 1/128, nWarpriestNeeded, bossSettings.genRange ) )
    end

    return handlers.default( args, chanceArrays )
end

function handlers.gw2( args )
    local bossSettings = args.colData
    local droprateMultiplier = 1 / (1 - tonumber( string.match( args['Droprate increase'], '%d+' ) ) / 200)

    for drop, data in pairs( bossSettings.drops ) do
        if not data.threshold then
            data.droprate = data.droprate * droprateMultiplier
            data.HMDroprate = data.HMDroprate * droprateMultiplier
        end
    end

    return handlers.default( args )
end

-- testHandler{colName='Gregorovic', currentKc=0, ['Droprate increase']='100%'}

function handlers.kingBlackDragon( args )
    local chanceArrays = arr{}

    if args["Last riders"] == false then
        local loreBooKArr = prob.noThresholdArr( 1/250, 250 )

        for kc = 251, 499 do
            loreBooKArr[kc] = 1 - (1 - loreBooKArr[kc - 1]) * (1 - 1 / (500 - kc))
        end

        for kc = #loreBooKArr + 1, args.colData.genRange do
            loreBooKArr[kc] = 1
        end

        table.insert( chanceArrays, loreBooKArr )
    end

    return handlers.default( args, chanceArrays )
end

-- testHandler{currentKc=0, colName='King Black Dragon'}

function handlers.theMagister( args )
    local chanceArrays = arr{}
    local nBooksNeeded =
          (args["The Magister's Journal 1"] == false and 1 or 0)
        + (args["The Magister's Journal 2"] == false and 1 or 0)
        + (args["The Magister's Journal 3"] == false and 1 or 0)
        + (args["The Magister's Journal 4"] == false and 1 or 0)
        + (args["The Magister's Journal 5"] == false and 1 or 0)

    if nBooksNeeded > 0 then
        table.insert( chanceArrays, prob.multiDropCountArr( 1/10, nBooksNeeded, args.colData.genRange ) )
    end

    return handlers.default( args, chanceArrays )
end

-- testHandler{currentKc=0, colName='The Magister'}

function handlers.nexAod( args )
    local chanceArrays = arr{}
    local groupSize = tonumber( args['Group size'] )
    local genRange = args.colData.genRange
    local nChestObtained =
          (args["Intricate shadow chest"] == true and 1 or 0)
        + (args["Intricate blood stained chest"] == true and 1 or 0)
        + (args["Intricate ice chest"] == true and 1 or 0)
        + (args["Intricate smoke-shrouded chest"] == true and 1 or 0)

    if args['Group size'] == '7+' then
        if args["Wand of the praesul"] == false then
            table.insert( chanceArrays, prob.noThresholdArr( 1/10000, genRange ) )
        end
        if args["Imperium core"] == false then
            table.insert( chanceArrays, prob.noThresholdArr( 1/10000, genRange ) )
        end
        if args["Praesul codex"] == false then
            table.insert( chanceArrays, prob.noThresholdArr( 9998/10000 * 1/(36 * 7), genRange ) )
        end
    else
        if args["Wand of the praesul"] == false then
            table.insert( chanceArrays, prob.noThresholdArr( 1/(85 * groupSize), genRange ) )
        end
        if args["Imperium core"] == false then
            table.insert( chanceArrays, prob.noThresholdArr( 1/(85 * groupSize), genRange ) )
        end
        if args["Praesul codex"] == false then
            table.insert( chanceArrays, prob.noThresholdArr( (1 - 2/(85 * groupSize)) * 1/(36 * groupSize), genRange ) )
        end
    end

    local chestsNeeded = 1
    if args["Title variant"] == 'Golden' then
        chestsNeeded = 4
    end
    if nChestObtained < chestsNeeded then
        table.insert( chanceArrays, prob.multiDropCountArr( 1/1000, chestsNeeded - nChestObtained, genRange ) )
    end

    return handlers.default( args, chanceArrays )
end

-- testHandler{currentKc=0, colName='Nex: Angel of Death', ['Group size']=2, ["Golden title variant"]=false}

function handlers.queenBlackDragon( args )
    local chanceArrays = arr{}
    local genRange = args.colData.genRange
    
    local nLoreBooks =
          (args["First dragonkin journal"] == true and 1 or 0)
        + (args["Second dragonkin journal"] == true and 1 or 0)
        + (args["Third dragonkin journal"] == true and 1 or 0)
        + (args["Fourth dragonkin journal"] == true and 1 or 0)

    if nLoreBooks < 4 then
        local loreArr = prob.multiDropCountArr( 1/9, 4 - max( nLoreBooks, 1 ), genRange )

        if nLoreBooks == 0 then
            -- First book is guaranteed so just shift everything to the right by 1
            table.insert( loreArr, 1, 0 )
            table.remove( loreArr ) -- pop last element
        end

        table.insert( chanceArrays, loreArr )
    end

    return handlers.default( args, chanceArrays )
end

function handlers.vorago( args )
    local chanceArrays = arr{}
    local genRange = args.colData.genRange
    local piles = tonumber( args['Lootpiles per kill'] )
    
    -- if the number of piles is not an integer, then there is a probability of getting either the lower or upper bounding integer
    local piles_lower = math.floor(piles)
    local piles_upper = math.ceil(piles)
    local piles_upper_chance = piles_upper==piles_lower and 0 or (piles - piles_lower)/(piles_upper - piles_lower)
    
    local piles_frac = piles / 5

    local d = 1/60 -- wand/singularity droprate per pile
    local vit = 1/1000 -- Vitalis droprate per kill
    local thresh = 200 -- Vitalis droprate per kill
    if args['Mode'] == 'Hard' then
        d = 1/30
        vit = 1/500
        if args['Bombi'] == false then
            table.insert( chanceArrays, prob.noThresholdArr( 1/50 , genRange ) )
        end
    end

    if args['Seismic wand'] == false then
        table.insert( chanceArrays, prob.noThresholdArr( d * piles_frac, genRange ) )
    end
    if args['Seismic singularity'] == false then
        table.insert( chanceArrays, prob.noThresholdArr( d * piles_frac , genRange ) )
    end
    if args['Tectonic energy'] == false then
    	local p_energy_per_pile = 4/5
    	local per_pile_lower = 1 - (1 - p_energy_per_pile)^piles_lower
    	local per_pile_upper = 1 - (1 - p_energy_per_pile)^piles_upper
    	local p_energy = per_pile_upper * piles_upper_chance + per_pile_lower * ( 1 - piles_upper_chance )
        table.insert( chanceArrays, prob.noThresholdArr( p_energy, genRange ) )
    end
    if args['Vitalis'] == false then
        table.insert( chanceArrays, prob.withThresholdArr( vit, thresh , args.currentKc, genRange ) )
    end

    return handlers.default( args, chanceArrays )
end

-- testHandler{colName='Vorago', currentKc=0, ['Lootpiles per kill']=1, ['Team members who own Vitalis']=0, Mode='Normal',
--     ['Seismic wand']=true, ['Seismic singularity']=true, ['Tectonic energy']=true, Vitalis=false}

function handlers.legiones( args )
    local chanceArrays = arr{}
    local genRange = args.colData.genRange
    local killOrder = arr{
        { order=args['Legio Primus'], items={ 'Ascension signet I', 'Legio Primulus' } },
        { order=args['Legio Secundus'], items={ 'Ascension signet II', 'Legio Secundulus' } },
        { order=args['Legio Tertius'], items={ 'Ascension signet III', 'Legio Tertiolus' } },
        { order=args['Legio Quartus'], items={ 'Ascension signet IV', 'Legio Quartulus' } },
        { order=args['Legio Quintus'], items={ 'Ascension signet V', 'Legio Quintulus' } },
        { order=args['Legio Sextus'], items={ 'Ascension signet VI', 'Legio Sextulus' } },
    }
    table.sort( killOrder, function(lhs, rhs) return lhs.order < rhs.order end )
    local dropData = {}

    if #killOrder:unique( function(x) return x.order end ) < 6 then
        return "Error: You can't kill two or more legions at the same time"
    end

    for _, legio in ipairs( killOrder ) do
        local items = {}
        if args[legio.items[1]] == false then
            table.insert( items, 1/30 )
        end
        if args[legio.items[2]] == false then
            table.insert( items, {d=1/750, t=900} )
        end
        if #items > 0 then
            table.insert( dropData, items )
        end
    end

    if #dropData > 0 then
        table.insert( chanceArrays, prob.dependentDropsArr( dropData, args.currentKc, genRange ) )
    end

    return handlers.default( args, chanceArrays )
end

-- testHandler{colName='Legiones', currentKc=0, ['Legio Primus']='1', ['Legio Secundus']='2', ['Legio Tertius']='3',
--     ['Legio Quartus']='4', ['Legio Quintus']='5', ['Legio Sextus']='6'}

function handlers.zamorak( args )
    local chanceArrays = arr{}
    local colData = args.colData
    local enrage = args['Mode or Enrage']
    local BLM = args['Include bad luck mitigation']=='Yes'
    local group = args['Group size']=='Group'
    
    -- structure to contain rates for each type of drop 
    local enrageData = {
    	roar = 0.165,
    	armour = 0.09,
    	pet = 1/300,
    }
    
    -- group vs solo only affects pet
    if group then 
    	enrageData.pet = 1/500
    end

	-- define rates for each group, from the enrage
    if enrage == 'Story' then
    	enrageData.unique = 1/500
    	enrageData.dex = 0.35
    	enrageData.bow = 0.125
    	args.colData.genRange = 80000
    elseif enrage == 'Normal' then
    	enrageData.unique = 1/100
    	enrageData.dex = 0.35
    	enrageData.bow = 0.125
    	args.colData.genRange = 20000
    elseif enrage == '0%' then
    	enrageData.unique = 1/100
    	enrageData.dex = 0.35
    	enrageData.bow = 0.125
    	args.colData.genRange = 20000
    elseif enrage == '20%' then
    	enrageData.unique = 1/99
    	enrageData.dex = 0.35
    	enrageData.bow = 0.125
    	args.colData.genRange = 20000
    elseif enrage == '50%' then
    	enrageData.unique = 1/97
    	enrageData.dex = 0.35
    	enrageData.bow = 0.125
    	args.colData.genRange = 20000
    elseif enrage == '100%' then
    	enrageData.unique = BLM and 1/46.85 or 1/80
    	enrageData.dex = 0.325
    	enrageData.bow = 0.15
    	args.colData.genRange = 10000
    elseif enrage == '150%' then
    	enrageData.unique = BLM and 1/45.41 or 1/77
    	enrageData.dex = 0.325
    	enrageData.bow = 0.15
    	args.colData.genRange = 10000
    elseif enrage == '200%' then
    	enrageData.unique = BLM and 1/43.03 or 1/72
    	enrageData.dex = 0.325
    	enrageData.bow = 0.15
    elseif enrage == '300%' then
    	enrageData.unique = BLM and 1/40.65 or 1/67
    	enrageData.dex = 0.325
    	enrageData.bow = 0.15
    	args.colData.genRange = 10000
    elseif enrage == '400%' then
    	enrageData.unique = BLM and 1/38.30 or 1/62
    	enrageData.dex = 0.325
    	enrageData.bow = 0.15
    	args.colData.genRange = 10000
    elseif enrage == '500%' then
    	enrageData.unique = BLM and 1/30.10 or 1/52
    	enrageData.dex = 0.30
    	enrageData.bow = 0.175
    	args.colData.genRange = 8000
    elseif enrage == '750%' then
    	enrageData.unique = BLM and 1/28.59 or 1/47
    	enrageData.dex = 0.29
    	enrageData.bow = 0.185
    	args.colData.genRange = 8000
    elseif enrage == '900%' then
    	enrageData.unique = BLM and 1/26.47 or 1/40
    	enrageData.dex = 0.285
    	enrageData.bow = 0.19
    	args.colData.genRange = 5000
    elseif enrage == '1000%' then
    	enrageData.unique = BLM and 1/18.68 or 1/37
    	enrageData.dex = 0.275
    	enrageData.bow = 0.20
    	args.colData.genRange = 5000
    elseif enrage == '1250%' then
    	enrageData.unique = BLM and 1/18.23 or 1/35
    	enrageData.dex = 0.265
    	enrageData.bow = 0.21
    	args.colData.genRange = 5000
    elseif enrage == '1500%' then
    	enrageData.unique = BLM and 1/17.29 or 1/31
    	enrageData.dex = 0.265
    	enrageData.bow = 0.21
    	args.colData.genRange = 5000
    elseif enrage == '2000%+' then
    	enrageData.unique = BLM and 1/12.92 or 1/28
    	enrageData.dex = 0.25
    	enrageData.bow = 0.225
    	args.colData.genRange = 5000
    else
    	enrageData = nil
    end
    
    local nBowPiecesNeeded = 0
    
	for item,data in spairs( colData.drops ) do
		if data.droptype == 'pet' then
			data.droprate = enrageData.pet
			data.threshold = 100
		elseif data.droptype == 'bow' then
			if args[item] == false then
				nBowPiecesNeeded = nBowPiecesNeeded + 1
			end
		else
			data.droprate = enrageData.unique * enrageData[data.droptype]
		end
	end
    
    if nBowPiecesNeeded > 0 then
        table.insert( chanceArrays, prob.multiDropCountArr( enrageData.unique * enrageData.bow, nBowPiecesNeeded, colData.genRange ) )
    end
    
    return handlers.default( args, chanceArrays )
end

function handlers.hermod( args )
    local chanceArrays = arr{}

    if args["Animated drumsticks"] == false then
        local drumstickArr = prob.noThresholdArr( 1/64, 1 )

        for kc = 2, 63 do
            drumstickArr[kc] = 1 - (1 - drumstickArr[kc - 1]) * (1 - 1 / (64 - kc))
        end

        for kc = #drumstickArr + 1, args.colData.genRange do
            drumstickArr[kc] = 1
        end

        table.insert( chanceArrays, drumstickArr )
    end

    return handlers.default( args, chanceArrays )
end

function handlers.telos( args )
    local chanceArrays = arr{}
    local colData = args.colData
    local enrage = tonumber(args['Enrage'])
    
    -- structure to contain rates for each type of drop 
    local enrageData = {
    	orb = 75/115,
    	dormant = 10/115,
    	pet = 1/700,
    	threshold = 300,
    }
    
    if enrage<100 then 
    	enrageData.pet = 1/1400
    end
    
    local teloschance = require('Module:Telos calculator')._calculateDroprate
    
    enrageData.unique = teloschance(enrage,1,false)
    args.colData.genRange = math.max(100/enrageData.unique,5000) -- genRange needs to be over 2,000,000 for very low enrages, but only 3000 for high enrages, so dynamically adjust

    local nOrbsNeeded = 0
    
	for item,data in spairs( colData.drops ) do
		if data.droptype == 'pet' then
			data.droprate = enrageData.pet
			data.threshold = enrageData.threshold
		elseif data.droptype == 'orb' then
			if args[item] == false then
				nOrbsNeeded = nOrbsNeeded + 1
			end
		else
			data.droprate = enrageData.unique * enrageData[data.droptype]
		end
	end
    
    if nOrbsNeeded > 0 then
        table.insert( chanceArrays, prob.multiDropCountArr( enrageData.unique * enrageData.orb, nOrbsNeeded, colData.genRange ) )
    end
    
    return handlers.default( args, chanceArrays )
end

function handlers.sanctum( args )
    local chanceArrays = arr{}
    
    local loreBooKArr = prob.noThresholdArr( 1/16, 1 )

    for kc = 2, 15 do
        loreBooKArr[kc] = 1 - (1 - loreBooKArr[kc - 1]) * (1 - 1 / (16 - kc))
    end

    for kc = #loreBooKArr + 1, args.colData.genRange do
        loreBooKArr[kc] = 1
    end

    if args["The Brood Mother"] == false then
        table.insert( chanceArrays, loreBooKArr )
    end
    if args["The Beast of Darkness"] == false then
        table.insert( chanceArrays, loreBooKArr )
    end
    if args["Death and Devourers"] == false then
        table.insert( chanceArrays, loreBooKArr )
    end

    return handlers.default( args, chanceArrays )
end

function handlers.archGlacor( args )
    local chanceArrays = arr{}
    local colData = args.colData
    local mode = args['Mode']
    local mechanics = tonumber(args['Mechanics'])
    local piles = tonumber(args['Piles'])
    local enrage = tonumber(args['Enrage'])
    
    local enrageData = {
    	nilas = 0,
    	dropped = 0,
    	core = 0,
    	piles = (mode=='Normal' and mechanics>=2 and piles) or 1,
    	threshold = 500,
    	remnants = 1/10
    }
    
    -- chances, quantities, and piles
    if mode == 'Hard' then
    	local glacorchance = require('Module:Arch-Glacor calculator')._uniqueChance 
    	enrageData.nilas = 1/100
    	enrageData.unique = glacorchance(enrage,1,false)
    	enrageData.dropped = 0.36 * enrageData.unique
    	enrageData.core = 0.24 * enrageData.unique
    	enrageData.pet = 1/1000
    	enrageData.remnants = 1/10
    else
    	if mechanics == 2 then
    		enrageData.nilas = (18/200 * 11/1000)
    		enrageData.remnants = 1-(1-18/200*989/1000-1/200*36/80)^enrageData.piles
    	elseif mechanics == 3 then
    		enrageData.nilas = (18/200 * 20/1000)
    		enrageData.remnants = 1-(1-18/200*980/1000-1/200*34/80)^enrageData.piles
    	elseif mechanics == 4 then
    		enrageData.nilas = (18/200 * 35/1000)
    		enrageData.remnants = 1-(1-18/200*965/1000-1/200*32/80)^enrageData.piles
    	elseif mechanics == 5 then
    		enrageData.nilas = (18/200 * 35/1000)
    		enrageData.dropped = 1/500
    		enrageData.remnants = 1-(1-18/200*965/1000-1/200*32/80)^enrageData.piles
    	end
    	enrageData.pet = 1/(18000 - 3000 * mechanics)
    end
    
    -- parse pet, items dropped directly, and crafting materials required 
    nCoresNeeded = -(args['Frozen core of Leng'] or 0)
    nNilasNeeded = -(args['Dark nilas'] or 0)
	for item,data in spairs( colData.drops ) do
		if data.droptype == 'pet' then
			data.droprate = enrageData.pet
			data.threshold = enrageData.threshold
		elseif data.droptype == 'dropped'  then
			if args[item] == false and (mode=='Hard' or mechanics==5) then
				data.droprate = 1-(1-enrageData.dropped)^enrageData.piles
			end
		elseif data.droptype == 'crafted' then
			if args[item] == false then
				nCoresNeeded = nCoresNeeded + data.corecost
				nNilasNeeded = nNilasNeeded + data.nilascost
			end
		end
	end
	
	-- remnants
	if args['Glacor remnants'] == false then
        table.insert( chanceArrays, prob.noThresholdArr( enrageData.remnants, colData.genRange ) )
	end
    
    -- cores are only ever 1 per kill
    if nCoresNeeded > 0 and mode=='Hard' then
        table.insert( chanceArrays, prob.multiDropCountArr( enrageData.core, nCoresNeeded, colData.genRange ) )
    end
    
    --nilas can be different quantities
    if nNilasNeeded > 0 then
    	if mode=='Hard' then
    		-- always 2 nilas at a time from hard mode
			table.insert( chanceArrays, prob.multiDropCountArr( enrageData.nilas, math.ceil(nNilasNeeded/2), colData.genRange ) )
    	elseif mechanics>=2 then
    		-- up to 3 separate rolls for nilas in normal mode, fudge it by saying 1 roll at chance x piles
			table.insert( chanceArrays, prob.multiDropCountArr( enrageData.nilas * enrageData.piles, nNilasNeeded, colData.genRange ) )
    	end
    end
    
    return handlers.default( args, chanceArrays )
end

function handlers.mazcab( args )
    local chanceArrays = arr{}
    local colData = args.colData
    local mode = args['Bosses killed']
    local reputation = yn(args['Maximum reputation'])
    
    local durzagArmour = reputation and 1/18 or 1/20
    local durzagCodex = 19/20 * 1/30
    local durzagTuzzy = 19/20 * 29/30 * 1/800
    local durzagPet = 1/300
    
    local yakaArmour = reputation and 1/18 or 1/20
    local yakaCodex = 19/20 * 1/30
    local yakaPet = 1/300
    
    local threshold = 60
    local thresholdTuzzy = 160
    
    -- count how many armour pieces are needed
    nBMArmourNeeded = 0
    nYakaArmourNeeded = 0
	for item,data in spairs( colData.drops ) do
		if data.droptype == 'bm' and args[item] == false then
			nBMArmourNeeded = nBMArmourNeeded + 1
		elseif data.droptype == 'yaka' and args[item] == false then
			nYakaArmourNeeded = nYakaArmourNeeded + 1
		end
	end
	
	--number of kills required depends strongly on which bosses are killed
	if mode == 'Beastmaster' then
		--armour pieces
		table.insert( chanceArrays, prob.multiDropCountArr( durzagArmour, nBMArmourNeeded, colData.genRange ) )
		-- codex
		if args["Mazcab codex"]==false then
        	table.insert( chanceArrays, prob.noThresholdArr( durzagCodex, colData.genRange ) )
        end
		-- tuzzy
		if args["Lil' Tuzzy"]==false then
        	table.insert( chanceArrays, prob.withThresholdArr( durzagTuzzy, thresholdTuzzy, args.currentKc, colData.genRange ) )
        end
		-- diddyzag
		if args["Diddyzag"]==false then
        	table.insert( chanceArrays, prob.withThresholdArr( durzagPet, threshold, args.currentKc, colData.genRange ) )
		end
    
    elseif mode == 'Yakamaru' then
		--armour pieces
		table.insert( chanceArrays, prob.multiDropCountArr( yakaArmour, nYakaArmourNeeded, colData.genRange ) )
		-- codex
		if args["Mazcab codex"]==false then
        	table.insert( chanceArrays, prob.noThresholdArr( yakaCodex, colData.genRange ) )
        end
		-- yakaminu
		if args["Yakaminu"]==false then
        	table.insert( chanceArrays, prob.withThresholdArr( yakaPet, threshold, args.currentKc, colData.genRange ) )
		end
    
	elseif mode == 'Full Raid' then
		--effectively two different chances at each item per kill
		
		--armour pieces
		table.insert( chanceArrays, prob.multiDropCountArr( durzagArmour, nBMArmourNeeded, colData.genRange ) )
		table.insert( chanceArrays, prob.multiDropCountArr( yakaArmour, nYakaArmourNeeded, colData.genRange ) )
		-- codex
		if args["Mazcab codex"]==false then
        	table.insert( chanceArrays, prob.noThresholdArr( 1-(1-durzagCodex)*(1-yakaCodex), colData.genRange ) )
        end
		-- tuzzy
		if args["Lil' Tuzzy"]==false then
        	table.insert( chanceArrays, prob.withThresholdArr( durzagTuzzy, thresholdTuzzy, args.currentKc, colData.genRange ) )
        end
		-- diddyzag
		if args["Diddyzag"]==false then
        	table.insert( chanceArrays, prob.withThresholdArr( durzagPet, threshold, args.currentKc, colData.genRange ) )
        end
		-- yakaminu
		if args["Yakaminu"]==false then
        	table.insert( chanceArrays, prob.withThresholdArr( yakaPet, threshold, args.currentKc, colData.genRange ) )
        end
		
	end
    
    return handlers.default( args, chanceArrays )
end

return handlers
-- </nowiki>