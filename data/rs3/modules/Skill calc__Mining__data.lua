--<nowiki>
--[=[
Notations found in this Module:
* name:     Name of product
* icon:      Alternate image location
* level:    Level required to complete
* xp:       Experience gained
* urns:     Indicates whether the item fills urns
* maxLevel: Highest level of an item an urn can be filled
* material: Materials required { #, "Item name", ...}
- Special case for alternate currencies: {#, value, "Item name", ...}
* mcount:   Material count - Number of materials required
- This allows for exclusion of items not found in the GE
* title:    Alternative name of object
- Used to clarify the difference from a similar object or offer a cleaner name
* mtrade:   Indicates whether the materials needed can be found in the GE
* trade:    Indicates whether the product can be found in the GE
* currency: Indicates an alternative currency being used
* value:    Specifies the products value in alternative currency
--]=]
local skillData = {}

return function(trainMethod)
    -- Popular Methods
    if trainMethod == "Core Ores" then
        local methods = 
        {
            {
                name        = "Tin ore",
				level       = 1,
				xp          = 10.56
			}, {
                name        = "Copper ore",
				level       = 1,
				xp          = 10.56
			}, {
				name        = "Iron ore",
				level       = 10,
				xp          = 32.64
			}, {
				name        = "Coal",
				level       = 20,
				xp          = 39.2
			}, {
				name        = "Silver ore",
				level       = 20,
				xp          = 39.2
			}, {
				name        = "Mithril ore",
				level       = 30,
				xp          = 69.12
			}, {
				name        = "Adamantite ore",
				level       = 40,
				xp          = 112.48
			}, {
				name        = "Luminite",
				level       = 40,
				xp          = 112.48
			}, {
				name        = "Gold ore",
				level       = 40,
				xp          = 112.48
			}, {
				name        = "Runite ore",
				level       = 50,
				xp          = 182.4
			}, {
				name        = "Orichalcite ore",
				level       = 60,
				xp          = 436.8
			}, {
				name        = "Drakolith",
				level       = 60,
				xp          = 436.8
			}, {
				name        = "Necrite ore",
				level       = 70,
				xp          = 416
			}, {
				name        = "Phasmatite",
				level       = 70,
				xp          = 416
			}, {
				name       = "Concentrated coal deposit",
				icon       = "Coal",
				level      = 70,
				xp         = 160,
				multiplier = 5
			}, {
				name        = "Banite ore",
				level       = 80,
				xp          = 557.6
			}, {
				name       = "Concentrated gold deposit",
				icon       = "Gold ore",
				level      = 80,
				xp         = 264,
				multiplier = 5
			}, {
				name        = "Light animica",
				level       = 90,
				xp          = 627
			}, {
				name        = "Dark animica",
				level       = 90,
				xp          = 627
			}
		}
	return methods
	end
	
	-- The Arc
	if trainMethod == "The Arc" then
		local methods = 
		{
			{
				name        = "Salty crabletine",
				icon        = "Sea salt",
				level       = 90,
				xp          = 249.6,
				currency    = "chimes",
				value       = 4,
				trade       = 0
			}, {
				name        = "Salty crablet",
				icon        = "Sea salt",
				level       = 91,
				xp          = 262.4,
				currency    = "chimes",
				value       = 4,
				trade       = 0
			}, {
				name        = "Alaea crablet",
				icon        = "Alaea sea salt",
				level       = 97,
				xp          = 480,
				currency    = "chimes",
				value       = 5,
				trade       = 0
			}, {
				name        = "Idol crablet",
				icon        = "Golden idol",
				level       = 98,
				xp          = 480,
				currency    = "chimes",
				value       = 50,
				trade       = 0
			}
		}
	return methods
	end
	
	-- Free only options
	if trainMethod == "Free-to-Play" then
		local methods = 
		{
			{
				name         = "Clay",
				level        = 1,
				xp           = 13.2
			}, {
				name         = "Copper ore",
				level        = 1,
				xp           = 10.56
			}, {
				name         = "Tin ore",
				level        = 1,
				xp           = 10.56
			}, {
				name         = "Rune essence",
				level        = 1,
				xp           = 13.2
			}, {
				name         = "Limestone",
				level        = 10,
				xp           = 40.8,
			}, {
				name         = "Blurite ore",
				level        = 10,
				xp           = 42,
				trade        = 0
			}, {
				name         = "Iron ore",
				level        = 10,
				xp           = 32.64
			}, {
				name         = "Limestone",
				level        = 10,
				xp           = 40.8
			}, {
				name         = "Coal",
				level        = 20,
				xp           = 39.2
			}, {
				name         = "Silver ore",
				level        = 20,
				xp           = 39.2
			}, {
				name         = "Mithril ore",
				level        = 30,
				xp           = 69.12
			}, {
				name         = "Adamantite ore",
				level        = 40,
				xp           = 112.48
			}, {
				name         = "Luminite",
				level        = 40,
				xp           = 112.48
			}, {
				name         = "Gold ore",
				level        = 40,
				xp           = 59.2
			}, {
				name         = "Runite ore",
				level        = 50,
				xp           = 182.4
			}
		}
	return methods
	end
	
	-- Members only options
	if trainMethod == "Members" then
		local methods = 
		{
			{
				name         = "Soft clay",
				level        = 1,
				xp           = 19.8,
			}, {
				name         = "Daeyalt ore",
				level        = 20,
				xp           = 57.6,
				trade        = 0
			}, {
				name         = "Pure essence",
				level        = 30,
				xp           = 13.2
			}, {
				name         = "Rubium",
				level        = 46,
				xp           = 29.6,
				trade        = 0
			}, {
				name         = "Orichalcite ore",
				level        = 60,
				xp           = 436.8,
			}, {
				name         = "Drakolith",
				level        = 60,
				xp           = 436.8
			}, {
				name         = "Necrite ore",
				level        = 70,
				xp           = 416
			}, {
				name         = "Phasmatite",
				level        = 70,
				xp           = 416
			}, {
				name         = "Living minerals",
				level        = 73,
				xp           = 416,
				multiplier   = 11
			}, {
				name         = "Concentrated coal rock",
				title        = "Concentrated coal",
				icon         = "Coal",
				level        = 70,
				xp           = 160,
				multiplier   = 5
			}, {
				name        = "Crystal fragment",
				level       = 75,
				xp          = 256,
				trade       = 0
			}, {
				name        = "Banite ore",
				level       = 80,
				xp          = 557.6
			}, {
				name        = "Concentrated gold rock",
				title       = "Concentrated gold",
				icon        = "Gold ore",
				level       = 80,
				xp          = 246,
				multiplier  = 5
			}, {
				name         = "Crystal-flecked sandstone",
				level        = 81,
				xp           = 32.8,
				trade        = 0
			}, {
				name         = "Red sandstone",
				level        = 81,
				xp           = 32.8,
				trade        = 0
			}, {
				name         = "Corrupted ore",
				title        = "Seren stones",
				level        = 89,
				xp           = 296.7,
				trade        = 0
			}, {
				name         = "Light animica",
				level        = 90,
				xp           = 672,
			}, {
				name         = "Dark animica",
				level        = 90,
				xp           = 672,
			}
		}
	return methods
	end

	-- Gemstone rocks
	if trainMethod == "Gemstone rocks" then
		local methods =
		{
			{
				name        = "Common gem rock",
				level       = 1,
				xp          = 13.2,
				icon        = "Uncut red topaz"
			}, {
				name        = "Uncommon gem rock",
				level       = 20,
				xp          = 39.2,
				icon        = "Uncut emerald"
			}, {
				name        = "Precious gem rock",
				level       = 25,
				xp          = 112.48,
				icon        = "Uncut ruby"
			}, {
				name        = "Rare gem rock",
				level       = 23,
				xp          = 416,
				icon        = "Uncut diamond"
			}, {
				name        = "Prifddinas gem rock",
				level       = 75,
				xp          = 368,
				icon        = "Uncut diamond"
				}
		}
	return methods
	end

	-- Dungeon
	if trainMethod == "Dungeoneering" then
		local methods = 
		{
			{
				name        = "Novite ore",
				level       = 1,
				xp          = 15,
                urns        = false,
				trade       = 0
			}, {
				name        = "Bathus ore",
				level       = 10,
				xp          = 27.5,
                urns        = false,
				trade       = 0
			}, {
				name        = "Marmaros ore",
				level       = 20,
				xp          = 41,
                urns        = false,
				trade       = 0
			}, {
				name        = "Kratonium ore",
				level       = 30,
				xp          = 56.5,
                urns        = false,
				trade       = 0
			}, {
				name        = "Fractite ore",
				level       = 40,
				xp          = 71,
                urns        = false,
				trade       = 0
			}, {
				name        = "Zephyrium ore",
				level       = 50,
				xp          = 85,
                urns        = false,
				trade       = 0,
				members     = true
			}, {
				name        = "Argonite ore",
				level       = 60,
				xp          = 100.5,
                urns        = false,
				trade       = 0,
				members     = true
			}, {
				name        = "Katagon ore",
				level       = 70,
				xp          = 117,
                urns        = false,
				trade       = 0,
				members     = true
			}, {
				name        = "Gorgonite ore",
				level       = 80,
				xp          = 131.5,
                urns        = false,
				trade       = 0,
				members     = true
			}, {
				name        = "Promethium ore",
				level       = 90,
				xp          = 148,
                urns        = false,
				trade       = 0,
				members     = true
			}
		}
	return methods
	end

	-- Urns
    if trainMethod == "Urns" then
        local methods = 
        {
            {
                name        = "Cracked mining urn",
                xp          = 525,
                urns        = false,
                maxLevel    = 10,
                material    = {1, "Cracked mining urn (no rune)", 1, "Earth rune"},
                mcount      = 2,
                trade       = 0
            }, {
                name        = "Cracked mining urn",
                title		= "Cracked mining urn (Urn Enhancer)",
                xp          = 546.3,
                urns        = false,
                maxLevel    = 10,
                material    = {1, "Cracked mining urn (no rune)", 1, "Earth rune", 1/150, "Divine charge"},
                mcount      = 3,
                trade       = 0,
                members     = true
            },{
                name        = "Fragile mining urn",
                xp          = 1200,
                urns        = false,
                maxLevel    = 30,
                material    = {1, "Fragile mining urn (no rune)", 1, "Earth rune"},
                mcount      = 2,
                trade       = 0
            },{
                name        = "Fragile mining urn",
                title		= "Fragile mining urn (Urn Enhancer)",
                xp          = 1250,
                urns        = false,
                maxLevel    = 30,
                material    = {1, "Fragile mining urn (no rune)", 1, "Earth rune", 1/150, "Divine charge"},
                mcount      = 3,
                trade       = 0,
                members     = true
            }, {
                name        = "Plain mining urn",
                xp          = 1950,
                urns        = false,
                maxLevel    = 50,
                material    = {1, "Plain mining urn (no rune)", 1, "Earth rune"},
                mcount      = 2,
                trade       = 0
            }, {
                name        = "Plain mining urn",
                title		= "Plain mining urn (Urn Enhancer)",
                xp          = 2031.2,
                urns        = false,
                maxLevel    = 50,
                material    = {1, "Plain mining urn (no rune)", 1, "Earth rune", 1/150, "Divine charge"},
                mcount      = 3,
                trade       = 0,
                members     = true
            },{
                name        = "Strong mining urn",
                xp          = 2400,
                urns        = false,
                maxLevel    = 70,
                material    = {1, "Strong mining urn (no rune)", 1, "Earth rune"},
                mcount      = 2,
                trade       = 0,
                members     = false
            }, {
                name        = "Strong mining urn",
                title		= "Strong mining urn (Urn Enhancer)",
                xp          = 2500,
                urns        = false,
                maxLevel    = 70,
                material    = {1, "Strong mining urn (no rune)", 1, "Earth rune", 1/150, "Divine charge"},
                mcount      = 3,
                trade       = 0,
                members     = true
            },{
                name        = "Decorated mining urn",
                xp          = 3750,
                urns        = false,
                maxLevel    = -1,
                material    = {1, "Decorated mining urn (no rune)", 1, "Earth rune"},
                mcount      = 2,
                trade       = 0,
                members     = true
            },{
                name        = "Decorated mining urn",
                title		= "Decorated mining urn (Urn Enhancer)",
                xp          = 3906.2,
                urns        = false,
                maxLevel    = -1,
                material    = {1, "Decorated mining urn (no rune)", 1, "Earth rune", 1/150, "Divine charge"},
                mcount      = 3,
                trade       = 0,
                members     = true
            },{
                name        = "Exquisite mining urn",
                xp          = 5468.7,
                urns        = false,
                maxLevel    = -1,
                material    = {1, "Exquisite mining urn (no rune)", 1, "Earth rune"},
                mcount      = 2,
                trade       = 0,
                members     = true
            },{
                name        = "Exquisite mining urn",
                title		= "Exquisite mining urn (Urn Enhancer)",
                xp          = 5742.1,
                urns        = false,
                maxLevel    = -1,
                material    = {1, "Exquisite mining urn (no rune)", 1, "Earth rune", 1/150, "Divine charge"},
                mcount      = 3,
                trade       = 0,
                members     = true
            }
        }
        return methods
    end
end
--</nowiki>