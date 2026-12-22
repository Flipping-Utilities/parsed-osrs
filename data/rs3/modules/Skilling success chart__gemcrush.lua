local ssc = require('Module:Skilling success chart')
local yesno = require('Module:Yesno')
local p = {}

local function apply_post_roll_buffs(invert, members)
	if invert == 'yes' then
	    return function(chance, level)
	    	if members and level >= 50 then
	    		return 0
	    	else
	    		return 1-chance
	    	end
	    end
	end
    return function(chance, level)
    	if members and level >= 50 then
    		return 1
    	else
    		return chance
    	end
    end
end


function p.get_chart_args(args)
    local ssc_args = {
        skill = 'crafting',
        showbefore = args.showbefore or 'no',
        xlabel = 'Crafting level',
        ylabel = 'Success chance',
        label = args.label or 'Crafting success chance',
        highLevel = 99
    }
    if args.invert == 'yes' then
    	ssc_args.ylabel = 'Crush chance'
    end

    -- Collect all base regimes first
    local base_regimes = {}
    local regime_index = 1
    while args['label' .. regime_index] do
        base_regimes[regime_index] = {
            label = args['label' .. regime_index],
            image = args['image' .. regime_index] or '',
            low = args['low' .. regime_index],
            high = args['high' .. regime_index],
            req = args['req' .. regime_index],
            color = args['color' .. regime_index],
            
        }
        regime_index = regime_index + 1
    end
    local output_index = 1
    for regime_index, base_regime in ipairs(base_regimes) do
        -- Add base regime
        ssc_args['label' .. output_index] = base_regime.label
        ssc_args['color' .. output_index] = base_regime.color
        ssc_args['image' .. output_index] = base_regime.image
        ssc_args['low' .. output_index] = base_regime.low
        ssc_args['high' .. output_index] = base_regime.high
        ssc_args['req' .. output_index] = base_regime.req
        ssc_args['post_roll_modifier' .. output_index] = apply_post_roll_buffs(args.invert, yesno(args['members' .. regime_index]))
        output_index = output_index + 1
    end

    return ssc_args
end

function p.main(frame)
    local args = frame.args
    return p._main(args)
end

function p._main(args)
    local ssc_args = p.get_chart_args(args)
    return ssc._main(ssc_args)
end


return p