local ssc = require('Module:Skilling success chart')
local yesno = require('Module:Yesno')
local pt = require('Module:Paramtest')
local hc = pt.has_content

local p = {}

-- Buffs that affect pickpocketing low/high values
-- Note that additive here is different than additive in post roll buffs; because
-- pre-roll buffs affect low/high values, which are integers, additive buffs
-- are not fractional! Post-roll buffs affect percent chances, and as such are 
-- probabilities between 0 and 1.
local pre_roll_buffs = {
}

local pre_roll_contexts = {
}

local post_roll_buffs = {
    aura1 = { type = "additive", amount = 0.03 },
    aura2 = { type = "additive", amount = 0.05 },
    aura3 = { type = "additive", amount = 0.07 },
    aura4 = { type = "additive", amount = 0.10 },
    aura5 = { type = "additive", amount = 0.15 },
    skillchompacobalt = { type = "additive", amount = 0.01 },
    skillchompaviridian = { type = "additive", amount = 0.02 },
    skillchompaazure = { type = "additive", amount = 0.03 },
    skillchompacrimson = { type = "additive", amount = 0.04 },
    skillchompacrystal = { type = "additive", amount = 0.05 },
    outfitshark = { type = "additive", amount = 0.05 },
    outfitfury = { type = "additive", amount = 0.07 },
    rodcrystal = { type = "additive", amount = 0.05 },
    rodtavia = { type = "additive", amount = 0.1 },
    perfectjuju = { type = "additive", amount = 0.05 },
    ringofwhispers = { type = "additive", amount = 0.03 }
}

local post_roll_contexts = {
    {
        short = "Basic",
        label = "Call of the sea (tier 1)",
        image = "Call of the sea aura.png",
        buff = { roll = post_roll_buffs.aura1 }
    },
    {
        short = "Greater",
        label = "Greater call of the sea aura (tier 2)",
        image = "Greater call of the sea aura.png",
        buff = { roll = post_roll_buffs.aura2 }
    },
    {
        short = "Master",
        label = "Master call of the sea (tier 3)",
        image = "Master call of the sea aura.png",
        buff = { roll = post_roll_buffs.aura3 }
    },
    {
        short = "Supreme",
        label = "Supreme call of the sea (tier 4)",
        image = "Supreme call of the sea aura.png",
        buff = { roll = post_roll_buffs.aura4 }
    },
    {
        short = "Legendary",
        label = "Legendary call of the sea (tier 5)",
        image = "Legendary call of the sea aura.png",
        buff = { roll = post_roll_buffs.aura5 }
    },
    {
        short = "Cobalt",
        label = "Cobalt skillchompa",
        image = "Cobalt skillchompa.png",
        buff = { roll = post_roll_buffs.skillchompacobalt }
    },
    {
        short = "Viridian",
        label = "Viridian skillchompa",
        image = "Viridian skillchompa.png",
        buff = { roll = post_roll_buffs.skillchompaviridian }
    },
    {
        short = "Azure",
        label = "Azure skillchompa",
        image = "Azure skillchompa.png",
        buff = { roll = post_roll_buffs.skillchompaazure }
    },
    {
        short = "Crimson",
        label = "Crimson skillchompa",
        image = "Crimson skillchompa.png",
        buff = { roll = post_roll_buffs.skillchompacrimson }
    },
    {
        short = "Crystal",
        label = "Crystal skillchompa",
        image = "Crystal skillchompa.png",
        buff = { roll = post_roll_buffs.skillchompacrystal }
    },
    {
        short = "Shark",
        label = "Shark outfit",
        image = "Shark head.png",
        buff = { roll = post_roll_buffs.outfitshark }
    },
    {
        short = "Fury shark",
        label = "Fury shark outfit",
        image = "Fury shark head.png",
        buff = { roll = post_roll_buffs.outfitfury }
    },
    {
        short = "Crystal rod",
        label = "Crystal rod",
        image = "Crystal rod.png",
        buff = { roll = post_roll_buffs.rodcrystal }
    },
    {
        short = "Tavia",
        label = "Tavia's rod",
        image = "Tavia's rod.png",
        buff = { roll = post_roll_buffs.rodtavia }
    },
    {
        short = "perfectjuju",
        label = "Perfect juju fishing",
        image = "Perfect juju fishing (4).png",
        buff = { roll = post_roll_buffs.perfectjuju }
    },
    {
        short = "ringofwhispers",
        label = "Ring of Whispers",
        image = "Ring of Whispers.png",
        buff = { roll = post_roll_buffs.ringofwhispers }
    }
}

local function buffs_are_applied(args)
    for _, context in ipairs(pre_roll_contexts) do
        if yesno(args[context.short]) then
            return true
        end
    end
    for _, context in ipairs(post_roll_contexts) do
        if yesno(args[context.short]) then
            return true
        end
    end
    return false
end

local function apply_buff(base, buff)
    if buff.type == "multiplicative" then
        return math.floor(base * (1 + buff.amount))
    elseif buff.type == "additive" then
        return base + buff.amount
    else
    	return base
    end
end

-- Pre-roll buffs are those that change low/high values
local function apply_pre_roll_buffs(args)
    return function(low, high, level)
        local modified_low = low
        local modified_high = high

        -- Apply each active buff in sequence
        for _, context in ipairs(pre_roll_contexts) do
            if yesno(args[context.short]) then
                modified_low = apply_buff(modified_low, context.buff.low)
                modified_high = apply_buff(modified_high, context.buff.high)
            end
        end

        return modified_low, modified_high
    end
end

-- Post roll buffs apply after the stat roll
local function apply_post_roll_buffs(args)
    return function(chance)
        local additive_modifier = 0

        for _, context in ipairs(post_roll_contexts) do
            if yesno(args[context.short]) then
            	additive_modifier = additive_modifier + context.buff.roll.amount
            end
        end

        return chance * (1 + additive_modifier)
    end
end

function p.get_chart_args(args)
    -- Take the variant of the aura received from the calculator and make that satisfy yesno
    for i,buff in ipairs({'aura','skillchompa','rod','outfit'}) do
	    local buff_type = args[buff]
	    if buff_type then
	        args[buff_type] = 'yes'
    	end
    end

    local ssc_args = {
        skill = 'fishing',
        showbefore = args.showbefore or 'no',
        xlabel = 'Fishing level',
        ylabel = 'Success chance',
        label = args.label or 'Fishing success chance'
    }

    -- Collect all base regimes first
    local base_regimes = {}
    local regime_index = 1
    while hc(args['label' .. regime_index]) do
        base_regimes[regime_index] = {
            label = args['label' .. regime_index],
            image = args['image' .. regime_index] or '',
            low = args['low' .. regime_index],
            high = args['high' .. regime_index],
            req = args['req' .. regime_index],
            altlow = args['altlow' .. regime_index],
            althigh = args['althigh' .. regime_index],
            altreq = args['altreq' .. regime_index]
        }
        regime_index = regime_index + 1
    end

    -- Add base regimes to ssc_args, then add buffed version if buffs are enabled
    local output_index = 1
    for _, base_regime in ipairs(base_regimes) do
        -- Add base regime
        ssc_args['label' .. output_index] = base_regime.label
        ssc_args['image' .. output_index] = base_regime.image
        ssc_args['low' .. output_index] = base_regime.low
        ssc_args['high' .. output_index] = base_regime.high
        ssc_args['req' .. output_index] = base_regime.req

        output_index = output_index + 1

        -- Add buffed version of this regime if buffs are enabled
        if buffs_are_applied(args) then
            ssc_args['label' .. output_index] = base_regime.label .. ' (buffed)'
            ssc_args['image' .. output_index] = 'Clan Avatar Citadel Skill Plot resource bonus.png'
            ssc_args['low' .. output_index] = base_regime.low
            ssc_args['high' .. output_index] = base_regime.high
            ssc_args['req' .. output_index] = base_regime.req
            ssc_args['post_roll_modifier' .. output_index] = apply_post_roll_buffs(args)

            output_index = output_index + 1
        end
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