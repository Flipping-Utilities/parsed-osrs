--[=[
     Notations found in this Module:
        * name:     Name of product
        * title:    Alternative name of object
            - Used to clarify the difference from a similar object or offer a cleaner name
        * icon:     Alternate image location
        * iconSize: Used to modify large images into an icon
        * level:    Level required to complete
        * xp:       Experience gained
        * members:  Indicates whether an item is members-only content
--]=]
return function(trainMethod)

    -- Dungeons
    if trainMethod == "Dungeons" then
    local methods = 
        {
            {
                name        = "Floor 1",
                title       = "Frozen - Floor 1",
                level       = 1,
                xp          = 15,
                members     = true
            }, {
                name        = "Floor 1",
                title       = "Frozen - Floor 1",
                level       = 15,
                xp          = 5,
                members     = true
            }, {
                name        = "Floor 1",
                title       = "Frozen - Floor 1",
                level       = 30,
                xp          = 6,
                members     = true
            }, {
                name        = "Floor 1",
                title       = "Frozen - Floor 1",
                level       = 45,
                xp          = 7,
                members     = true
            }, {
                name        = "Floor 1",
                title       = "Frozen - Floor 1",
                level       = 60,
                xp          = 169.7,
                members     = true
            }, {
                name        = "Floor 1",
                title       = "Frozen - Floor 1",
                level       = 60.1,
                xp          = 509.1,
                members     = true
            }, {
                name        = "Floor 1",
                title       = "Frozen - Floor 1",
                level       = 75,
                xp          = 950,
                members     = true
            }, {
                name        = "Floor 1",
                title       = "Frozen - Floor 1",
                level       = 75.1,
                xp          = 50,
                members     = true
            }, {
                name        = "Floor 1",
                title       = "Frozen - Floor 1",
                level       = 80,
                xp          = 70,
                members     = true
            }, {
                name        = "Floor 1",
                title       = "Frozen - Floor 1",
                level       = 85,
                xp          = 100,
                members     = true
            }, {
                name        = "Floor 1",
                title       = "Frozen - Floor 1",
                level       = 90,
                xp          = 125,
                members     = true
            }
        }
        return methods
    end
end