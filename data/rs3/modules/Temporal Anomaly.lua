local formcalc = require("Module:Form calculator")._main
local p = {}

function p.main(frame)
    local dictionary = {
    ["None/Tank"] = "tank",
    ["Hood of subjugation"] = "subj",
    ["Virtus mask"] = "virtus",
    ["Superior Zuriel's hood"] = "supzuriel",
    ["Tectonic mask"] = "tect",
    ["Elite tectonic mask"] = "etect",
    ["Mask of Tumeken's resplendence"] = "tumeken",
    ["Masterwork magic hat"] = "masterwork",

    ["Garb of subjugation"] = "subj",
    ["Virtus robe top"] = "virtus",
    ["Superior Zuriel's robe top"] = "supzuriel",
    ["Tectonic robe top"] = "tect",
    ["Elite tectonic robe top"] = "etect",
    ["Robe top of Tumeken's resplendence"] = "tumeken",
    ["Masterwork magic robe top"] = "masterwork",

    ["Gown of subjugation"] = "subj",
    ["Virtus robe legs"] = "virtus",
    ["Superior Zuriel's robe bottom"] = "supzuriel",
    ["Tectonic robe bottom"] = "tect",
    ["Elite tectonic robe bottom"] = "etect",
    ["Robe bottom of Tumeken's resplendence"] = "tumeken",
    ["Masterwork magic robe bottom"] = "masterwork",

    ["Gloves of subjugation"] = "subj",
    ["Virtus gloves"] = "virtus",
    ["Kerapac's wrist wraps"] = "wraps",
    ["Celestial handwraps"] = "celestials",
    ["Enhanced Kerapac's wrist wraps"] = "enhwraps",
    ["Gloves of Tumeken's resplendence"] = "tumeken",
    ["Masterwork magic gloves"] = "masterwork",

    ["Boots of subjugation"] = "subj",
    ["Virtus boots"] = "virtus",
    ["Blast diffusion boots"] = "blastdiffusion",
    ["Hailfire boots"] = "hailfire",
    ["Enhanced blast diffusion boots"] = "enhblast",
    ["Boots of Tumeken's resplendence"] = "tumeken",
    ["Masterwork magic boots"] = "masterwork",
}
    local args = frame.args
    local hat = dictionary[args.hat] or "tank"
    local top = dictionary[args.top] or "tank"
    local bottoms = dictionary[args.bottoms] or "tank"
    local gloves = dictionary[args.gloves] or "tank"
    local boots = dictionary[args.boots] or "tank"
    
    local hat_values = {
    	tank = 0,
    	subj = 17.5,
        virtus = 20,
        supzuriel = 22,
        tect = 22.5,
        etect = 23,
        tumeken = 23.7,
        masterwork = 25,
    }
    local robe_top_values = {
    	tank = 0,
    	subj = 26.2,
        virtus = 30,
        supzuriel = 33,
        tect = 33.7,
        etect = 34.5,
        tumeken = 35.6,
        masterwork = 37.5,
    }
    local robe_bottom_values = {
    	tank = 0,
    	subj = 21.8,
        virtus = 25,
        supzuriel = 27.5,
        tect = 28.1,
        etect = 28.7,
        tumeken = 29.6,
        masterwork = 31.2
    }
    local glove_values = {
    	tank = 0,
    	subj = 10.9,
        virtus = 12.5,
        wraps = 13.2,
        celestials = 14.0,
        enhwraps = 14.0,
        tumeken = 14.8,
        masterwork = 15.6,
    }
    local boot_values = {
    	tank = 0,
    	subj = 10.9,
        virtus = 12.5,
        blastdiffusion = 12.5,
        hailfire = 14,
        enhblast = 14,
        tumeken = 14.8,
        masterwork = 15.6,
    }
    
    local value = hat_values[hat] + robe_top_values[top] + robe_bottom_values[bottoms] + glove_values[gloves] + boot_values[boots]
    if not value then
        return "Error: invalid armour selection"
    end

    return string.format("Chance to reset magic abilities with [[Temporal Anomaly]] is %.3f%%",value/8)
end

return p