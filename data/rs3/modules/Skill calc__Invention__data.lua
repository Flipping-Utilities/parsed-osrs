--[=[
     Notations found in this Module:
        * name:     Name of product
        * icon:      Alternate image location
        * level:    Level required to complete
        * xp:       Experience gained
        * material: Materials required { #, "Item name", ...}
            - Special case for alternate currencies: {#, value, "Item name", ...}
        * mcount:   Material count - Number of materials required
            - This allows for exclusion of items not found in the GE
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * mtrade:   Indicates whether the materials needed can be found in the GE
        * trade:    Indicates whether the product can be found in the GE
        * techTree: The technology tree to which a manufactured device belongs
        * techTreeTitle: The text to appear in the table instead of whatever's in 'techTree'
        * members:  Indicates whether an item is members-only content
--]=]
local skillData = {}
 
return function(trainMethod)
 
    -- Harvest
    if trainMethod == "Disassembling" then
        local methods = 
        {
            {
                icon     = "Augmentor",
				title    = "Level 5 Augmented Item (Tier 70)",
				name     = "Calculator:Equipment experience by tier",
                level    = 4,
                xp       = 91800,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 5 Augmented Item (Tier 75)",
				name     = "Calculator:Equipment experience by tier",
                level    = 4,
                xp       = 99900,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 5 Augmented Item (Tier 77)",
				name     = "Calculator:Equipment experience by tier",
                level    = 4,
                xp       = 103140,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 5 Augmented Item (Tier 78)",
				name     = "Calculator:Equipment experience by tier",
                level    = 4,
                xp       = 104760,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 5 Augmented Item (Tier 80)",
				name     = "Calculator:Equipment experience by tier",
                level    = 4,
                xp       = 108000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 5 Augmented Item (Tier 85)",
				name     = "Calculator:Equipment experience by tier",
                level    = 4,
                xp       = 116100,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 5 Augmented Item (Tier 87)",
				name     = "Calculator:Equipment experience by tier",
                level    = 4,
                xp       = 119340,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 5 Augmented Item (Tier 88)",
				name     = "Calculator:Equipment experience by tier",
                level    = 4,
                xp       = 120960,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 5 Augmented Item (Tier 90)",
				name     = "Calculator:Equipment experience by tier",
                level    = 4,
                xp       = 124200,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 5 Augmented Item (Tier 92)",
				name     = "Calculator:Equipment experience by tier",
                level    = 4,
                xp       = 127440,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 5 Augmented Item (Tier 99)",
				name     = "Calculator:Equipment experience by tier",
                level    = 4,
                xp       = 138780,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 6 Augmented Item (Tier 70)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 122400,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 6 Augmented Item (Tier 75)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 133200,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 6 Augmented Item (Tier 77)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 137520,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 6 Augmented Item (Tier 78)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 139680,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 6 Augmented Item (Tier 80)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 144000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 6 Augmented Item (Tier 85)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 154800,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 6 Augmented Item (Tier 87)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 159120,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 6 Augmented Item (Tier 88)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 161280,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 6 Augmented Item (Tier 90)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 165600,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 6 Augmented Item (Tier 92)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 169920,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 6 Augmented Item (Tier 99)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 185040,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 7 Augmented Item (Tier 70)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 168300,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 7 Augmented Item (Tier 75)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 183150,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 7 Augmented Item (Tier 77)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 189090,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 7 Augmented Item (Tier 78)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 192060,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 7 Augmented Item (Tier 80)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 198000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 7 Augmented Item (Tier 85)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 212850,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 7 Augmented Item (Tier 87)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 218790,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 7 Augmented Item (Tier 88)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 221760,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 7 Augmented Item (Tier 90)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 227700,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 7 Augmented Item (Tier 92)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 233640,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 7 Augmented Item (Tier 99)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 254430,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 8 Augmented Item (Tier 70)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 229500,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 8 Augmented Item (Tier 75)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 249750,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 8 Augmented Item (Tier 77)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 257850,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 8 Augmented Item (Tier 78)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 261900,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 8 Augmented Item (Tier 80)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 270000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 8 Augmented Item (Tier 85)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 290250,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 8 Augmented Item (Tier 87)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 298350,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 8 Augmented Item (Tier 88)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 302400,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 8 Augmented Item (Tier 90)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 310500,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 8 Augmented Item (Tier 92)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 318600,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 8 Augmented Item (Tier 99)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 346950,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 70)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 321300,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 75)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 349650,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 77)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 360990,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 78)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 366660,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 80)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 378000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 85)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 406350,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 87)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 417690,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 88)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 423360,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 90)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 434700,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 92)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 446040,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 99)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 485730,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10-20 Augmented Item (Tier 70)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 459000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10-20 Augmented Item (Tier 75)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 499500,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10-20 Augmented Item (Tier 77)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 515700,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10-20 Augmented Item (Tier 78)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 523800,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10-20 Augmented Item (Tier 80)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 540000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10-20 Augmented Item (Tier 85)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 580500,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10-20 Augmented Item (Tier 87)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 596700,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10-20 Augmented Item (Tier 88)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 604800,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10-20 Augmented Item (Tier 90)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 621000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10-20 Augmented Item (Tier 92)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 637200,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10-20 Augmented Item (Tier 99)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 693900,
                trade    = false,
                members  = true
            }
        }
        return methods
    end
 
    -- Convert to experience without energy
    if trainMethod == "Siphoning" then
        local methods = 
        {
            {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 70)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 168300,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 75)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 183150,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 77)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 189090,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 78)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 192060,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 80)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 198000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 85)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 212850,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 87)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 218790,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 88)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 221760,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 90)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 227700,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 92)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 233640,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 9 Augmented Item (Tier 99)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 254430,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10 Augmented Item (Tier 70)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 229500,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10 Augmented Item (Tier 75)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 249750,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10 Augmented Item (Tier 77)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 257850,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10 Augmented Item (Tier 78)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 261900,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10 Augmented Item (Tier 80)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 270000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10 Augmented Item (Tier 85)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 290250,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10 Augmented Item (Tier 87)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 298350,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10 Augmented Item (Tier 88)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 302400,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10 Augmented Item (Tier 90)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 310500,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10 Augmented Item (Tier 92)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 318600,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 10 Augmented Item (Tier 99)",
				name     = "Calculator:Equipment experience by tier",
                level    = 27,
                xp       = 346950,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 11 Augmented Item (Tier 70)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 321300,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 11 Augmented Item (Tier 75)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 349650,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 11 Augmented Item (Tier 77)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 360990,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 11 Augmented Item (Tier 78)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 366660,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 11 Augmented Item (Tier 80)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 378000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 11 Augmented Item (Tier 85)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 406350,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 11 Augmented Item (Tier 87)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 417690,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 11 Augmented Item (Tier 88)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 423360,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 11 Augmented Item (Tier 90)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 434700,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 11 Augmented Item (Tier 92)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 446040,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 11 Augmented Item (Tier 99)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 485730,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 12-20 Augmented Item (Tier 70)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 459000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 12-20 Augmented Item (Tier 75)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 499500,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 12-20 Augmented Item (Tier 77)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 515700,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 12-20 Augmented Item (Tier 78)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 523800,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 12-20 Augmented Item (Tier 80)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 540000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 12-20 Augmented Item (Tier 85)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 580500,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 12-20 Augmented Item (Tier 87)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 596700,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 12-20 Augmented Item (Tier 88)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 604800,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 12-20 Augmented Item (Tier 90)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 621000,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 12-20 Augmented Item (Tier 92)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 637200,
                trade    = false,
                members  = true
            }, {
                icon     = "Augmentor",
				title    = "Level 12-20 Augmented Item (Tier 99)",
				name     = "Calculator:Equipment experience by tier",
                level    = 60,
                xp       = 693900,
                trade    = false,
                members  = true
            }
        }
        return methods
    end
    
    -- Things built at inventor's workbench
    if trainMethod == "Manufacturing" then
        local methods = 
        {
        	{
    			name = "Augmentor",
        		level = 2,
        		xp = 495,
        		material = {225, "Incandescent energy", 45, "Base parts", 45, "Flexible parts", 45, "Tensile parts", 8, "Enhancing components", 7, "Powerful components"},
        		mcount = 1,
        		trade = true,
        		members = true
    		}, {
        		name = "Weapon gizmo shell",
        		level = 3,
        		xp = 550,
        		material = {10, "Blade parts", 5, "Crafted parts", 2, "Strong components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Divine charge",
        		level = 4,
        		xp = 220,
        		material = {225, "Incandescent energy", 20, "Simple parts"},
        		mcount = 1,
        		trade = true,
        		members = true
        	}, {
        		name = "Gizmo dissolver",
        		level = 8,
        		xp = 770,
        		material = {1, "Vial", 35, "Organic parts", 35, "Clear parts"},
        		mcount = 1,
        		trade = true,
        		members = true
        	}, {
        		name = "Equipment dissolver",
        		level = 16,
        		xp = 770,
        		material = {1, "Vial", 35, "Organic parts", 35, "Clear parts"},
        		mcount = 1,
        		trade = true,
        		members = true
        	}, {
        		name = "Armour gizmo shell",
        		level = 16,
        		xp = 550,
        		material = {10, "Deflecting parts", 5, "Crafted parts", 2, "Protective components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Augmentation dissolver",
        		level = 16,
        		xp = 99,
        		material = {1, "Vial", 35, "Delicate parts", 35, "Cover parts"},
        		mcount = 1,
        		trade = true,
        		members = true
        	}, {
        		name = "Junk refiner",
        		level = 22,
        		xp = 500,
        		material = {1, "Rune bar", 50, "Crafted parts", 200, "Junk"},
        		mcount = 1,
        		trade = true,
        		members = true
        	}, {
        		name = "Tool gizmo shell",
        		level = 22,
        		xp = 550,
        		material = {10, "Head parts", 5, "Crafted parts", 2, "Precise components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Fishing rod-o-matic",
        		level = 22,
        		xp = 1430,
        		material = {1, "Fishing rod", 80, "Flexible parts", 60, "Base parts", 6, "Dextrous components", 4, "Swift components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Pyro-matic",
        		level = 22,
        		xp = 1430,
        		material = {1, "Tinderbox", 80, "Flexible parts", 60, "Base parts", 6, "Ethereal components", 4, "Imbued components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Hammer-tron",
        		level = 22,
        		xp = 1430,
        		material = {1, "Hammer", 80, "Flexible parts", 60, "Base parts", 6, "Powerful components", 4, "Subtle components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Soul-in-a-box",
        		level = 24,
        		xp = 550,
        		material = {500, "Soul rune", 150, "Tensile parts", 50, "Smooth parts", 10, "Subtle components", 10, "Pious components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Urn enhancer",
        		level = 24,
        		xp = 550,
        		material = {500, "Soul rune", 100, "Tensile parts", 100, "Clear parts", 10, "Subtle components", 10, "Precise components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Equipment siphon",
        		level = 27,
        		xp = 300,
        		material = {50, "Simple parts", 5, "Dextrous components", 5, "Precious components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Tight spring",
        		quantity = 20,
        		level = 43,
        		xp = 100,
        		material = {120, "Tensile parts", 1, "Subtle components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Crystal tool siphon",
        		level = 54,
        		xp = 650,
        		material = {50, "Clear parts", 10, "Crystal parts", 5, "Imbued components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Fishing accumulator",
        		level = 60,
        		xp = 660,
        		material = {1, "Decorated fishing urn (empty)", 40, "Base parts", 20, "Spiritual parts", 1, "Powerful components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Auto-screener v1.080",
        		level = 67,
        		xp = 2000,
        		material = {500, "Organic parts", 500, "Tensile parts", 500, "Crafted parts", 15, "Variable components", 15, "Precious components", 15, "Enhancing components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Small gizmo bag",
        		level = 75,
        		xp = 600,
        		material = {75, "Spiritual parts", 30, "Padded parts", 75, "Crafted parts"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Mechanised siphon",
        		level = 77,
        		xp = 4500,
        		material = {5, "Equipment siphon", 200, "Magic parts", 50, "Precious components", 50, "Dextrous components", 50, "Enhancing components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Lightbulb hat",
        		level = 87,
        		xp = 693,
        		material = {1, "Light orb", 340, "Head parts", 290, "Delicate parts", 32, "Light components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Pogo stick",
        		level = 91,
        		xp = 11000,
        		material = {2, "Royal torsion spring", 500, "Tensile parts", 500, "Stave parts", 100, "Swift components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Spirit tree re-rooter",
        		level = 92,
        		xp = 250,
        		material = {5, "Organic parts", 2, "Living components", 2, "Fungal components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Portable fairy ring",
        		level = 94,
        		xp = 250,
        		material = {5, "Organic parts", 2, "Healthy components", 2, "Fungal components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Medium gizmo bag",
        		level = 95,
        		xp = 1800,
        		material = {1, "Small gizmo bag", 40, "Flexible parts", 75, "Crafted parts", 10, "Evasive components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Herb protector",
        		level = 96,
        		xp = 250,
        		material = {1, "Plant cure", 30, "Organic parts", 2, "Healthy components"},
        		mcount = 1,
        		trade = true,
        		members = true
        	}, {
        		name = "Enchanted notepaper",
        		level = 97,
        		xp = 200,
        		material = {1, "Elder logs", 5, "Astral rune", 15, "Magic parts", 1, "Ethereal components"},
        		mcount = 2,
        		trade = false,
        		members = true
        	}, {
        		name = "Whetstone (device)",
        		title = "Whetstone",
        		level = 100,
        		xp = 300,
        		material = {1, "Hammer", 5, "Base parts", 5, "Deflecting parts"},
        		mcount = 1,
        		trade = true,
        		members = true
        	}, {
        		name = "Divine-o-matic vacuum",
        		level = 101,
        		xp = 5000,
        		material = {180, "Metallic parts", 750, "Smooth parts", 120, "Powerful components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Divine charge (empty)",
        		level = 101,
        		xp = 120,
        		material = {20, "Simple parts"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Miraculous treatment",
        		level = 104,
        		xp = 350,
        		material = {50, "Magic parts", 4, "Living components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Flatpack depacker",
        		level = 109,
        		xp = 2300,
        		material = {20, "Crafted parts", 20, "Head parts", 2, "Sharp components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Teleportation compactor",
        		level = 110,
        		xp = 600,
        		material = {20, "Magic parts", 1, "Imbued components", 5, "Enhancing components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Potion reservoir",
        		level = 112,
        		xp = 150,
        		material = {1, "Potion flask", 5, "Simple parts", 5, "Clear parts"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Combat dummy MKII",
        		level = 113,
        		xp = 600,
        		material = {15, "Deflecting parts", 2, "Strong components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Equipment separator",
        		level = 115,
        		xp = 9000,
        		material = {400, "Clear parts", 35, "Ethereal components", 35, "Precious components", 35, "Protective components", 2, "Undead components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Large gizmo bag",
        		level = 118,
        		xp = 3600,
        		material = {1, "Medium gizmo bag", 75, "Crafted parts", 10, "Light components", 20, "Precious components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Mechanised chinchompa",
        		techTree = "Cave goblin technology tree",
        		techTreeTitle = "Cave goblin",
        		level = 50,
        		xp = 7150,
        		material = {50, "Red chinchompa", 65, "Plated parts", 65, "Connector parts", 5, "Living components"},
        		mcount = 1,
        		trade = true,
        		members = true
        	}, {
        		name = "Woodcutting accumulator",
        		techTree = "Cave goblin technology tree",
        		techTreeTitle = "Cave goblin",
        		level = 50,
        		xp = 660,
        		material = {1, "Decorated woodcutting urn (empty)", 40, "Base parts", 20, "Spiritual parts", 1, "Sharp components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "B.A.N.K. Stander",
        		techTree = "Cave goblin technology tree",
        		techTreeTitle = "Cave goblin",
        		level = 60,
        		xp = 1110,
        		material = {1, "Adamant bar", 10, "Refined components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Monkey mind-control helmet",
        		techTree = "Cave goblin technology tree",
        		techTreeTitle = "Cave goblin",
        		level = 60,
        		xp = 6050,
        		material = {1, "Monkey talisman", 420, "Head parts", 25, "Crystal parts", 50, "Living components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Dungeoneering party simulator",
        		techTree = "Cave goblin technology tree",
        		techTreeTitle = "Cave goblin",
        		level = 70,
        		xp = 1240,
        		material = {200, "Dungeoneering token", 25, "Connector parts", 25, "Padded parts", 1, "Evasive components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Electrified trap",
        		techTree = "Cave goblin technology tree",
        		techTreeTitle = "Cave goblin",
        		level = 70,
        		xp = 550,
        		material = {1, "Box trap", 30, "Connector parts", 15, "Stave parts", 1, "Stunning components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Oldak coil",
        		techTree = "Cave goblin technology tree",
        		techTreeTitle = "Cave goblin",
        		level = 70,
        		xp = 2760,
        		material = {2, "Rune bar", 150, "Metallic parts", 15, "Heavy components", 15, "Imbued components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Sprinkler MK1",
        		techTree = "Dwarven technology tree",
        		techTreeTitle = "Dwarven",
        		level = 50,
        		xp = 1880,
        		material = {1, "Bucket of water", 200, "Head parts", 200, "Metallic parts", 15, "Living components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Mining accumulator",
        		techTree = "Dwarven technology tree",
        		techTreeTitle = "Dwarven",
        		level = 50,
        		xp = 660,
        		material = {1, "Decorated mining urn (empty)", 40, "Base parts", 20, "Spiritual parts", 1, "Heavy components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Book switcher",
        		techTree = "Dwarven technology tree",
        		techTreeTitle = "Dwarven",
        		level = 60,
        		xp = 71.5,
        		material = {1, "Adamant bar", 15, "Magic parts", 15, "Spiritual parts"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Calorie bomb (empty)",
        		title = "Calorie bomb",
        		techTree = "Dwarven technology tree",
        		techTreeTitle = "Dwarven",
        		level = 60,
        		xp = 770,
        		material = {1, "Empty pot", 75, "Cover parts", 25, "Organic parts"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Auto-sanctifier",
        		techTree = "Dwarven technology tree",
        		techTreeTitle = "Dwarven",
        		level = 70,
        		xp = 1760,
        		material = {10, "Clean marrentill", 80, "Spiritual parts", 40, "Cover parts", 1, "Pious components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Kinetic cyclone",
        		techTree = "Dwarven technology tree",
        		techTreeTitle = "Dwarven",
        		level = 70,
        		xp = 2760,
        		material = {2, "Rune bar", 150, "Plated parts", 15, "Heavy components", 15, "Sharp components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Dungeoneering lock melter",
        		techTree = "Dwarven technology tree",
        		techTreeTitle = "Dwarven",
        		level = 70,
        		xp = 1320,
        		material = {1, "Lockpick", 50, "Smooth parts", 30, "Tensile parts", 2, "Ethereal components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Lab coat top",
        		level = 69,
        		xp = 451,
        		material = {2, "Fine cloth", 220, "Padded parts", 190, "Cover parts", 25, "Protective components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Lab coat legs",
        		level = 69,
        		xp = 451,
        		material = {2, "Fine cloth", 220, "Cover parts", 190, "Deflecting parts", 25, "Dextrous components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}, {
        		name = "Energy barrel",
        		level = 98,
        		xp = 780,
        		material = {225, "Incandescent energy", 300, "Magic parts", 25, "Evasive components", 25, "Light components"},
        		mcount = 1,
        		trade = false,
        		members = true
        	}
        }
        return methods
    end
    
    -- Things built at a workbench using ancient components
    if trainMethod == "Manufacturing - Ancient" then
        local methods = 
        {
        	{
        		name = "Ancient armour gizmo shell",
        		level = 85,
        		xp = 700,
        		material = {20, "Deflecting parts", 20, "Historic components", 2, "Classic components", 2, "Protective components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Ancient tool gizmo shell",
        		level = 85,
        		xp = 700,
        		material = {20, "Head parts", 20, "Historic components", 2, "Classic components", 2, "Precise components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Ancient weapon gizmo shell",
        		level = 85,
        		xp = 700, 
        		material = {20, "Blade parts", 20, "Historic components", 2, "Classic components", 2, "Strong components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Enhanced fishing rod-o-matic",
        		level = 93,
        		xp = 2860,
        		material = {1, "Fishing rod-o-matic", 100, "Historic components", 5, "Classic components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Enhanced hammer-tron",
        		level = 93,
        		xp = 2860,
        		material = {1, "Hammer-tron", 100, "Historic components", 5, "Classic components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Enhanced pyro-matic",
        		level = 93,
        		xp = 2860,
        		material = {1, "Pyro-matic", 100, "Historic components", 5, "Classic components"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}, {
        		name = "Small crate (classic components)",
        		level = 20,
        		xp = 100,
        		material = {25, "Padded parts", 1, "Protective components", 100, "Classic components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Small crate (historic components)",
        		level = 20,
        		xp = 100,
        		material = {25, "Padded parts", 1, "Protective components", 100, "Historic components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Small crate (vintage components)",
        		level = 20,
        		xp = 100,
        		material = {25, "Padded parts", 1, "Protective components", 5, "Vintage components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Small crate (timeworn components)",
        		level = 20,
        		xp = 100,
        		material = {25, "Padded parts", 1, "Protective components", 5, "Timeworn components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Large crate (classic components)",
        		level = 20,
        		xp = 250,
        		material = {100, "Padded parts", 2, "Protective components", 1000, "Classic components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Large crate (historic components)",
        		level = 20,
        		xp = 250,
        		material = {100, "Padded parts", 2, "Protective components", 1000, "Historic components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Large crate (vintage components)",
        		level = 20,
        		xp = 250,
        		material = {100, "Padded parts", 2, "Protective components", 25, "Vintage components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		name = "Large crate (timeworn components)",
        		level = 20,
        		xp = 250,
        		material = {100, "Padded parts", 2, "Protective components", 25, "Timeworn components"},
        		mcount = 0,
        		trade = true,
        		members = true
        	}, {
        		icon = "XP Capacitor 5000 (inactive)",
        		name = "XP Capacitor 5000",
        		level = 106,
        		xp = 900,
        		material = {10, "Refined components", 100, "Historic components", 5, "Classic components", 100, "Clear parts"},
        		mcount = 0,
        		trade = false,
        		members = true
        	}
        }
        return methods
    end
end