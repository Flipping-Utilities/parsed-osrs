local ssc = require('Module:Skilling success chart')
local yesno = require('Module:Yesno')
local pt = require('Module:Paramtest')
local hc = pt.has_content

local p = {}

local params_copied = {
	'label', 'image', 'low', 'high', 'req', 'altlow', 'althigh', 'exponent'
}

local post_roll_buffs = {
    aura1 = { type = "additive", amount = 0.02 },
    aura2 = { type = "additive", amount = 0.04 },
    aura3 = { type = "additive", amount = 0.06 },
    aura4 = { type = "additive", amount = 0.08 },
    aura5 = { type = "additive", amount = 0.10 },
    crystal_mask = { type = "additive", amount = 0.15 },
    light_form = { type = "additive", amount = 0.15 },-- on top of 0.15 from cmask
    lockpick = { type = "additive", amount = 0.03 },
    masterlockpick = { type = "additive", amount = 0.07 },
    soulinabox = { type = "additive", amount = 0.02 },
    glovesofsilence = { type = "additive", amount = 0.05 },
    ardougnecloak = { type = "additive", amount = 0.10 },
    ringofvitur = { type = "additive", amount = 0.05 },
    magpie = { type = "additive", amount = 0.03 },
    winterweek = { type = "additive", amount = 0.2 }
}

local post_roll_contexts = {
    {
        short = "One",
        label = "One finger discount",
        image = "Thieving.png",
        buff = { roll = post_roll_buffs.aura1 }
    },
    {
        short = "Two",
        label = "Two finger discount",
        image = "Thieving.png",
        buff = { roll = post_roll_buffs.aura2 }
    },
    {
        short = "Three",
        label = "Three finger discount",
        image = "Thieving.png",
        buff = { roll = post_roll_buffs.aura3 }
    },
    {
        short = "Four",
        label = "Four finger discount",
        image = "Thieving.png",
        buff = { roll = post_roll_buffs.aura4 }
    },
    {
        short = "Five",
        label = "Five finger discount",
        image = "Thieving.png",
        buff = { roll = post_roll_buffs.aura5 }
    },
    {
        short = "crystal_mask",
        label = "Crystal Mask",
        image = "Crystal mask icon.png",
        buff = { roll = post_roll_buffs.crystal_mask }
    },
    {
        short = "light_form",
        label = "Crystal Mask + Light Form",
        image = "Light form.png",
        buff = { roll = post_roll_buffs.light_form }
    },
    {
        short = "Lockpick",
        label = "Lockpick",
        image = "Lockpick.png",
        buff = { roll = post_roll_buffs.lockpick }
    },
    {
        short = "Master thief's lockpick",
        label = "Master thief's lockpick",
        image = "Master thief's lockpick.png",
        buff = { roll = post_roll_buffs.masterlockpick }
    },
    {
        short = "soulinabox",
        label = "Soul-in-a-box",
        image = "Soul-in-a-box.png",
        buff = { roll = post_roll_buffs.soulinabox }
    },
    {
        short = "glovesofsilence",
        label = "Gloves of silence",
        image = "Gloves of silence.png",
        buff = { roll = post_roll_buffs.glovesofsilence }
    },
    {
        short = "ardougnecloak",
        label = "Ardougne cloak 4",
        image = "Ardougne cloak 4.png",
        buff = { roll = post_roll_buffs.ardougnecloak }
    },
    {
        short = "ringofvitur",
        label = "Ring of Vitur",
        image = "Ring of Vitur.png",
        buff = { roll = post_roll_buffs.ringofvitur }
    },
    {
        short = "magpie",
        label = "Magpie",
        image = "Magpie.png",
        buff = { roll = post_roll_buffs.magpie }
    },
    {
        short = "winterweek",
        label = "Winter Week",
        image = "Santa hat.png",
        buff = { roll = post_roll_buffs.winterweek }
    },
}

local function buffs_are_applied(args)
    for _, context in ipairs(post_roll_contexts) do
        if yesno(args[context.short]) then
            return true
        end
    end
    return false
end

-- Post roll buffs apply after the stat roll
local function apply_post_roll_buffs(args)
	mw.logObject(args)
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
    local aura_type = args.aura
    if aura_type and aura_type ~= 'None' then
        args[aura_type] = 'yes'
    end
    local lp_type = args.lockpickused
    if lp_type and lp_type ~= 'None' then
    	args[lp_type] = 'yes'
    end

    local ssc_args = {
        skill = 'thieving',
        showbefore = args.showbefore or 'no',
        xlabel = 'Thieving level',
        ylabel = 'Success chance',
        label = args.label or 'Thieving success chance',
        lowLevel = tonumber(args.lowLevel) or 1,
        highLevel = tonumber(args.highLevel) or 120
    }

    -- Collect all base regimes first
    local base_regimes = {}
    local regime_index = 1
    while args['label' .. regime_index] do
        base_regimes[regime_index] = {
            label = args['label' .. regime_index],
            image = args['image' .. regime_index] or 'Thieving.png',
            low = args['low' .. regime_index],
            high = args['high' .. regime_index],
            req = args['req' .. regime_index],
            altlow = args['altlow' .. regime_index],
            althigh = args['althigh' .. regime_index],
            altreq = args['altreq' .. regime_index],
            exponent = args['exponent' .. regime_index]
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
        ssc_args['exponent' .. output_index] = base_regime.exponent

        output_index = output_index + 1

        -- Add buffed version of this regime if buffs are enabled
        if buffs_are_applied(args) then
            ssc_args['label' .. output_index] = base_regime.label .. ' (buffed)'
            ssc_args['image' .. output_index] = 'Clan Avatar Citadel Skill Plot resource bonus.png'
            ssc_args['low' .. output_index] = base_regime.low
            ssc_args['high' .. output_index] = base_regime.high
            ssc_args['req' .. output_index] = base_regime.req
        	ssc_args['exponent' .. output_index] = base_regime.exponent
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

function p.makecalc(frame)
    local args = frame:getParent().args
	return p._makecalc(args)
end
function p._makecalc(args)
	local name = args.name or 'Thieving success calculator'
	local calcnum  = tonumber(mw.ext.VariablesLua.var('success_chance_calc_counter', 1))
	local id = string.gsub(mw.title.getCurrentTitle().fullText, "[ %(%)%.\',/:]", '_') .. '-'..calcnum
	mw.ext.VariablesLua.vardefine('success_chance_calc_counter', calcnum+1)
	local thieving_type = args.type
	local out = {
		'module=Thieving success calculator',
		'name='..name,
		'form=ThievingSuccessForm-'..id,
		'result=ThievingSuccessResult-'..id,
		'autosubmit=disabled'
	}
	local i = 1
	while hc(args['label'..i]) do
		for j,param in ipairs(params_copied) do
			if hc(args[param..i]) then
				table.insert(out, 'param='..param..i..'||'..args[param..i]..'|hidden')
			end
		end
		i = i + 1
	end
	if tonumber(args.lowLevel) then
		table.insert(out,'param=highLevel||'..args.lowLevel..'|hidden')
	end
	if tonumber(args.highLevel) then
		table.insert(out,'param=highLevel||'..args.highLevel..'|hidden')
	end
	local outdated = ''
	table.insert(out, 'param=aura|[[Dodgy Derek\'s Dirty Deals|Dodgy Derek\'s Finger Discount]]|None|buttonselect|None,One,Two,Three,Four,Five')
	table.insert(out, 'param=ringofvitur|[[File:Ring of Vitur.png|link=]] [[Ring of Vitur]] worn|false|toggleswitch|||+5% success chance')
	table.insert(out, 'param=magpie|[[File:Magpie chathead.png|30x30px|link=]] [[Magpie]] familiar|false|toggleswitch|||+3% success chance')
	if thieving_type == 'pickpocket' then
		outdated = [===[<table class="messagebox obsolete plainlinks">
		<tr>
		<td width="40px">[[File:Steel full helm old.png|center|link=]]</td>
		<td>'''This calculator is outdated due to the [[2026 early-game rebalance#Pickpocketing|2026 early-game rebalance's pickpocketing changes]].</td>
	</table>]===]
		outdated = ''
		table.insert(out, 'param=crystal_mask|[[File:Crystal Mask icon.png|30x30px|link=]] [[Crystal Mask]] applied|false|toggleswitch||light_form|+15% success chance.')
		table.insert(out, 'param=light_form|[[File:Light Form.png|30x30px|link=]] [[Light Form]] used|false|toggleswitch|||Additional +15% success chance.')
		table.insert(out, 'param=glovesofsilence|[[File:Gloves of silence.png|link=]] [[Gloves of silence]]/[[File:Exoskeleton bracers.png|link=]]exoskeleton bracers worn|false|toggleswitch|||+5% success chance; gloves and bracers give the same bonus')
		table.insert(out, 'param=ardougnecloak|[[File:Ardougne cloak 3.png|link=]] [[Ardougne achievements]]|false|toggleswitch|||+10% success chance after medium Ardougne achievements is completed, just applies within east and west Ardougne; applies everywhere once hard Ardougne achievements are complete')
		table.insert(out, 'param=soulinabox|[[File:Soul-in-a-box.png|link=]] [[Soul-in-a-box]] active|false|toggleswitch|||+2% success chance')
	elseif thieving_type == 'chest' or thieving_type == 'door' then
		table.insert(out, 'param=lockpickused|[[File:Lockpick.png|link=]] Lockpick used|None|buttonselect|None,Lockpick,Master thief\'s lockpick')
	end
	
	return outdated..'<div class="jcConfig">\n'..table.concat(out, '\n')..'\n</div>\n<div class="thieving-success-wrapper success-chart-calc-wrapper">\n<div class="thieving-success-form success-chart-calc-form" id="ThievingSuccessForm-'..id..'">Please select choices and submit the form.</div>\n<div class="thieving-success-result success-chart-calc-result" id="ThievingSuccessResult-'..id..'">\n'..p._main(args)..'\n</div>\n</div>'
end

return p