{{Documentation}}
{{Helper module
|name = SkillUtils
|fname1 = jagex_interpolate(low, high, level)
|ftype1 = number, number, integer
|fuse1 = Uses the Jagex interpolation function to give a "stat_random" success roll given a skill check low value, high value, and player level. Generally used as a Bernoulli trial roll with probability of success (jagex_interpolate(low, high, level) + 1)/256
|fname2 = stat_roll(low, high, level, mult)
|ftype2 = number, number, integer, number
|fuse2 = Determines the probability of success of the Bernoulli trial described in jagex_interpolate, with optional parameter mult (currently used only in Woodcutting).
}}