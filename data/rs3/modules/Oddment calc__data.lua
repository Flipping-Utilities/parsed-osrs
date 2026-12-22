--[=[
     Notations found in this Module:
        * name:      Name of product
        * icon:      Alternate image location
        * qty:       Quantity per purchase
        * limit:     Max purchase per day
        * cost:      Cost in Oddments
--]=]

--local oddmentsStoreData = {}
return function(skill)
    local items = 
    {
        {
            name         = "Medium prismatic fallen star",
            qty          = 1,
            limit        = 100,
            cost         = 175,
        },{
            name         = "Medium prismatic lamp",
            qty          = 1,
            limit        = 60,
            cost         = 250,
        },{
            name         = "Advanced pulse core",
            qty          = 2,
            limit        = 80,
            cost         = 250,
        },{
            name         = "Cinder core",
            qty          = 2,
            limit        = 80,
            cost         = 250,
        }
    }
    
    local additionalItem = {}
    
    if (skill == 'Agility' or skill == 'Test') then
    	additionalItem = {
            name         = "Silverhawk down",
            qty          = 25,
            cost         = 200,
        }
    	table.insert(items, additionalItem)
    end
    if (skill == 'Smithing' or skill == 'Test') then
    	additionalItem = {
            name         = "Protean bar",
            qty          = 75,
            limit        = 30,
            cost         = 500,
        }
    	table.insert(items, additionalItem)
    end
    if (skill == 'Invention' or skill == 'Test') then
    	additionalItem = {
            name         = "Protean cog",
            qty          = 75,
            limit        = 30,
            cost         = 500,
        }
    	table.insert(items, additionalItem)
    end
    if (skill == 'Crafting' or skill == 'Test') then
    	additionalItem = {
            name         = "Protean hide",
            qty          = 75,
            limit        = 30,
            cost         = 500,
        }
    	table.insert(items, additionalItem)
    end
    if (skill == 'Firemaking' or skill == 'Fletching' or skill == 'Test') then
    	additionalItem = {
            name         = "Protean logs",
            note         = {Firemaking = "Assuming the protean logs are burnt on [[Bonfire#Firemaking_boost|Bonfire]] (with >4 others) only", Fletching = "Assuming logs are fletched only"},
            qty          = 75,
            limit        = 30,
            cost         = 500,
        }
    	table.insert(items, additionalItem)
    end
    if (skill == 'Divination' or skill == 'Test') then
    	additionalItem = {
            name         = "Protean memory",
            note         = "Assuming the appropriate [[Divination#Boons|boons]] are unlocked",
            qty          = 75,
            limit        = 30,
            cost         = 500,
        }
    	table.insert(items, additionalItem)
    end
    if (skill == 'Construction' or skill == 'Test') then
    	additionalItem = {
            name         = "Protean plank",
            note         = "Assuming using as [[mahogany plank]]s",
            qty          = 75,
            limit        = 30,
            cost         = 500,
        }
    	table.insert(items, additionalItem)
    end
    if (skill == 'Hunter' or skill == 'Test') then
    	additionalItem = {
            name         = "Protean trap",
            note         = "Assuming all traps are successful in catching",
            qty          = 75,
            limit        = 30,
            cost         = 500,
        }
    	table.insert(items, additionalItem)
    end

    return items
end