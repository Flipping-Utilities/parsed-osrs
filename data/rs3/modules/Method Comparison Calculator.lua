local p = {}

-- Helper function to pluralize a word based on a number
local function pluralize(number, singular, plural)
    if math.abs(number) == 1 then
        return singular
    else
        return plural
    end
end

function p.calculate(frame)
    local args = frame:getParent().args

    -- Get global inputs, converting to numbers and providing fallbacks
    local goal_xp = tonumber(args.goal_xp) or 0
    local opportunity_gp_hr = tonumber(args.opportunity_gp_hr) or 0

    -- Get values for Method A, with a fallback for the name
    local name_a = args.name_a or 'Method A'
    local net_gp_a = tonumber(args.net_profit_a) or 0
    local xp_a = tonumber(args.total_xp_a) or 0

    -- Get values for Method B, with a fallback for the name
    local name_b = args.name_b or 'Method B'
    local net_gp_b = tonumber(args.net_profit_b) or 0
    local xp_b = tonumber(args.total_xp_b) or 0

    -- --- Effective XP/hr Calculation for Method A ---
    local time_cost_a = 0
    if net_gp_a < 0 and opportunity_gp_hr > 0 then
        time_cost_a = math.abs(net_gp_a) / opportunity_gp_hr
    end
    local total_time_a = 1 + time_cost_a
    local exphr_a = 0
    if xp_a > 0 and total_time_a > 0 then
        exphr_a = xp_a / total_time_a
    end

    -- --- Effective XP/hr Calculation for Method B ---
    local time_cost_b = 0
    if net_gp_b < 0 and opportunity_gp_hr > 0 then
        time_cost_b = math.abs(net_gp_b) / opportunity_gp_hr
    end
    local total_time_b = 1 + time_cost_b
    local exphr_b = 0
    if xp_b > 0 and total_time_b > 0 then
        exphr_b = xp_b / total_time_b
    end

    -- --- Calculate Time to Goal (in hours) ---
    local hours_a = math.huge
    if exphr_a > 0 then
        hours_a = goal_xp / exphr_a
    end

    local hours_b = math.huge
    if exphr_b > 0 then
        hours_b = goal_xp / exphr_b
    end

    -- --- Format the final results and generate wikitext ---
    local verdict_line1 = ''
    if hours_a < hours_b then
        local time_diff = hours_b - hours_a
        verdict_line1 = string.format("The optimal method is %s, saving you %.2f %s.", name_a, time_diff, pluralize(time_diff, "hour", "hours"))
    elseif hours_b < hours_a then
        local time_diff = hours_a - hours_b
        verdict_line1 = string.format("The optimal method is %s saving you %.2f %s.", name_b, time_diff, pluralize(time_diff, "hour", "hours"))
    elseif hours_a ~= math.huge then
        verdict_line1 = 'Both methods are equally effective.'
    end
    
    -- Generate the styled output table
    local output = '{| class="wikitable mw-datatable"\n'
    output = output .. '|-\n'
    output = output .. '! colspan="2" | Calculator Results\n'
    output = output .. '|-\n'
    output = output .. '| colspan="2" | ' .. verdict_line1 .. '\n'
    output = output .. '|-\n'
    output = output .. '! Method !! Time to Goal\n'
    output = output .. '|-\n'
    
    -- Row for Method A
    local time_a_text = hours_a == math.huge and 'N/A' or string.format("%.2f %s", hours_a, pluralize(hours_a, "hour", "hours"))
    output = output .. '| ' .. name_a .. '\n'
    output = output .. '| ' .. time_a_text .. '\n'
    output = output .. '|-\n'
    
    -- Row for Method B
    local time_b_text = hours_b == math.huge and 'N/A' or string.format("%.2f %s", hours_b, pluralize(hours_b, "hour", "hours"))
    output = output .. '| ' .. name_b .. '\n'
    output = output .. '| ' .. time_b_text .. '\n'
    output = output .. '|}'

    -- Return the final styled string
    return output
end

return p