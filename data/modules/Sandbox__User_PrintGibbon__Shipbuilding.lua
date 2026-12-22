
local p = {}

local data = mw.loadData(
    "Module:Sandbox/User:PrintGibbon/Shipbuilding/data"
)

-- Components we expect every boat to have (sans facilities).
local components = {
    { key = "boatsize", label = "Boat size" },
    { key = "hull", label = "Hull", type = "hull" },
    { key = "helm", label = "Helm", type = "helm" },
    { key = "mast", label = "Mast and sails", type = "mast" },
    { key = "keel", label = "Keel", type = "keel" },
}

local function getArg(args, key)
    return mw.text.trim(tostring(args[key] or ""))
end

local function normalize(value)
    return mw.ustring.lower(mw.text.trim(value or ""))
end

-- Check whether a component or facility is unselected.
local function isUnselected(value)
    local normalized = normalize(value)

    return normalized == "" or normalized == "none"
end

local function displayValue(value)
    if isUnselected(value) then
        return "Not selected"
    end

    return mw.text.nowiki(value)
end

-- Add materials to running totals.
local function addMaterials(totals, materials)
    for item, quantity in pairs(materials or {}) do
        totals[item] = (totals[item] or 0) + quantity
    end
end

local facilitySlots = {
    raft = {
        { slot = 1, key = "raft_facility1", tierKey = "raft_facility1_tier" },
    },

    skiff = {
        { slot = 1, key = "skiff_facility1", tierKey = "skiff_facility1_tier" },
        { slot = 3, key = "skiff_facility3", tierKey = "skiff_facility3_tier" },
        { slot = 4, key = "skiff_facility4", tierKey = "skiff_facility4_tier" },
        { slot = 5, key = "skiff_facility5", tierKey = "skiff_facility5_tier" },
        { slot = 6, key = "skiff_facility6", tierKey = "skiff_facility6_tier" },
        { slot = 7, key = "skiff_facility7", tierKey = "skiff_facility7_tier" },
    },

    sloop = {
        { slot = 1, key = "sloop_facility1", tierKey = "sloop_facility1_tier" },
        { slot = 3, key = "sloop_facility3", tierKey = "sloop_facility3_tier" },
        { slot = 4, key = "sloop_facility4", tierKey = "sloop_facility4_tier" },
        { slot = 5, key = "sloop_facility5", tierKey = "sloop_facility5_tier" },
        { slot = 6, key = "sloop_facility6", tierKey = "sloop_facility6_tier" },
        { slot = 7, key = "sloop_facility7", tierKey = "sloop_facility7_tier" },
        { slot = 8, key = "sloop_facility8", tierKey = "sloop_facility8_tier" },
        { slot = 9, key = "sloop_facility9", tierKey = "sloop_facility9_tier" },
        { slot = 10, key = "sloop_facility10", tierKey = "sloop_facility10_tier" },
        { slot = 11, key = "sloop_facility11", tierKey = "sloop_facility11_tier" },
        { slot = 12, key = "sloop_facility12", tierKey = "sloop_facility12_tier" },
        { slot = 13, key = "sloop_facility13", tierKey = "sloop_facility13_tier" },
    },
}

local facilityNames = {
    ["cargo hold"] = "cargoHold",
    ["cannon"] = "cannon",
    ["salvaging hook"] = "salvagingHook",
    ["trawling net"] = "trawlingNet",
    ["chum station"] = "chumStation",
    ["wind catcher"] = "windCatcher",
    ["crystal extractor"] = "crystalExtractor",
    ["teleportation focus"] = "teleportationFocus",
    ["fathom stone"] = "fathomStone",
    ["bosun's workbench"] = "bosunsWorkbench",
    ["ballistic attractor"] = "ballisticAttractor",
    ["salvaging station"] = "salvagingStation",
    ["range"] = "range",
    ["keg"] = "keg",
    ["anchor"] = "anchor",
}

local function isAllowedFacility(boatSize, slot, facilityId)
    local rules = data.hotspotRules[boatSize]
    if not rules or not rules[slot] then
        return false
    end

    for _, allowed in ipairs(rules[slot]) do
        if allowed == facilityId then
            return true
        end

        local group = data.facilityGroups[allowed]
        if group then
            for _, groupFacility in ipairs(group) do
                if groupFacility == facilityId then
                    return true
                end
            end
        end
    end

    return false
end


local function addFacility(totals, facilityId, tier)
    local facility = data.facilities[facilityId]

    if not facility then
        return false, "Missing facility data: " .. facilityId
    end

    if facility.hasTiers then
        if not facility.tiers then
            return false, "Tier data has not been added yet for " .. facilityId
        end

        local tierData = facility.tiers[normalize(tier)]

        if not tierData then
		    return false,
		        "Invalid tier '" .. tostring(tier)
		        .. "' for facility: " .. facilityId
		end

        addMaterials(totals, tierData.materials)
    else
        addMaterials(totals, facility.materials)
    end

    return true
end

local facilityTierGroups = {
    cargoHold = "cargo",

    cannon = "metal",
    salvagingHook = "metal",

    trawlingNet = "net",

    chumStation = "chum",
    windCatcher = "wind",
    teleportationFocus = "teleport",
    fathomStone = "fathom",
}

local function debugArguments(args)
    local output = {}

    for key, value in pairs(args) do
        if tostring(key):find("facility") then
            table.insert(
                output,
                tostring(key) .. " = " .. tostring(value)
            )
        end
    end

    table.sort(output)

    return table.concat(output, "\n")
end

local function processFacilities(args, boatSize, totals)
	mw.log("SHIPBUILDING FACILITY ARGUMENTS:\n" .. debugArguments(args))
    local errors = {}
    local counts = {
        cannon = 0,
        salvagingHook = 0,
        trawlingNet = 0,
    }

    local slots = facilitySlots[boatSize] or {}

    for _, slotData in ipairs(slots) do
        local selected = getArg(args, slotData.key)

        if not isUnselected(selected) then
            local facilityId = facilityNames[normalize(selected)]

            if not facilityId then
                table.insert(
                    errors,
                    "Unknown facility in hotspot " .. slotData.slot
                )

            elseif not isAllowedFacility(
                boatSize,
                slotData.slot,
                facilityId
            ) then
                table.insert(
                    errors,
                    "Facility " .. selected
                        .. " is not allowed in hotspot "
                        .. slotData.slot
                )

            else
                counts[facilityId] = (counts[facilityId] or 0) + 1

                -- Determine the tier parameter from the facility
                local tierGroup = facilityTierGroups[facilityId]
				local tier = nil
				
				if tierGroup then
				    local tierKey = slotData.key .. "_" .. tierGroup
				    tier = getArg(args, tierKey)
				
				    if tier == nil or tier == "" then
				        table.insert(
				            errors,
				            "DEBUG: Missing tier for "
				                .. facilityId
				                .. " | Expected parameter: "
				                .. tierKey
				                .. " | Received: "
				                .. tostring(tier)
				        )
				    end
				end

                -- Add facility materials
                local success, err = addFacility(
                    totals,
                    facilityId,
                    tier
                )

                if not success then
                    table.insert(errors, err)
                end
            end
        end
    end

    -- Enforce maximum facility counts
    for facilityId, count in pairs(counts) do
        if count > 2 then
            table.insert(
                errors,
                "Maximum of 2 " .. facilityId .. " facilities allowed"
            )
        end
    end

    return errors
end

local function processOptionalComponent(totals, args, componentKey)
    local selected = normalize(getArg(args, componentKey))

    if selected ~= "yes" then
        return nil
    end

    local component = data.optionalComponents[componentKey]

    if not component then
        return "Missing data for " .. componentKey
    end

    addMaterials(totals, component.materials)
    return nil
end

-- Look up and calculate components.
local function addComponent(totals, componentType, boatSize, tier)
    local componentData = data.components[componentType]

    if not componentData then
        return false, "Invalid component type: " .. componentType
    end

    local boatData = componentData[boatSize]

    if not boatData then
        return false, "Invalid boat size for " .. componentType
    end

    local component = boatData[tier]

    if not component then
        return false, "Invalid " .. componentType .. " tier: " .. tier
    end

    addMaterials(totals, component.materials)

    return true
end

-- Generate list of components outputs, along with checks to display errors.
local function buildSelections(args)
    local output = {}
    local selections = {}

    local boatSize = normalize(getArg(args, "boatsize"))

    table.insert(output, "'''Boat components'''")
    table.insert(output, "")

    for _, component in ipairs(components) do
        local value = getArg(args, component.key)

        -- Rafts cannot have a keel.
        if component.key == "keel" and boatSize == "raft" then
            value = ""
        end

        table.insert(
            output,
            "* '''" .. component.label .. ":''' "
                .. displayValue(value)
        )

        selections[component.key] = value
    end

    table.insert(output, "")
    table.insert(output, "'''Facilities'''")

    local facilityCount = 0

	local slots = facilitySlots[boatSize] or {}
	local facilityCount = 0
	
	for _, slotData in ipairs(slots) do
	    local value = getArg(args, slotData.key)
	
	    if not isUnselected(value) then
	        table.insert(
	            output,
	            "* '''Hotspot " .. slotData.slot .. ":''' "
	                .. displayValue(value)
	        )
	
	        facilityCount = facilityCount + 1
	    end
	end
	
	if boatSize == "skiff" or boatSize == "sloop" then
	    local inoculation = getArg(args, "inoculationstation")
	
	    table.insert(
	        output,
	        "* '''Inoculation station:''' " .. displayValue(inoculation)
	    )
	end
	
	if facilityCount == 0 then
	    table.insert(output, "* No facilities selected.")
	end

    return table.concat(output, "\n"), selections
end

local function buildMaterialsTable(totals)
    local output = {}

    table.insert(
        output,
        '{| class="wikitable mw-collapsible lighttable sortable"'
    )
    table.insert(output, "|+ Shipbuilding materials list")
    table.insert(output, "!colspan=2 |Item")
    table.insert(output, "!Quantity")
    table.insert(output, "!Cost")

    -- Sort materials alphabetically.
    local items = {}

    for item, quantity in pairs(totals) do
        table.insert(items, {
            name = item,
            quantity = quantity,
        })
    end

    table.sort(items, function(a, b)
        return a.name < b.name
    end)

    -- Generate one row per material.
    for _, entry in ipairs(items) do
        local item = entry.name
        local quantity = entry.quantity

        table.insert(output, "|-")
        table.insert(
            output,
            "|{{Plinkt|" .. item .. "|pic=" .. item .. ""
        )
        table.insert(output, "|" .. quantity)
        table.insert(
            output,
            "|Coins|GEPrice|" .. item .. "|" .. quantity .. ""
        )
    end

    table.insert(output, "|}")

    return table.concat(output, "\n")
end

-- Main calculator entry point.
function p.boat(frame)
    local args = frame.args

    local output = buildSelections(args)
    local totals = {}

    local boatSize = normalize(getArg(args, "boatsize"))

    local errors = {}

    -- Calculate core boat components.
    for _, component in ipairs(components) do
        if component.type then
            local tier = normalize(getArg(args, component.key))

            -- Ignore unselected components and raft keels.
            if not isUnselected(tier)
                and not (component.key == "keel" and boatSize == "raft") then

                local success, err = addComponent(
                    totals,
                    component.type,
                    boatSize,
                    tier
                )

                if not success then
                    table.insert(errors, err)
                end
            end
        end
    end
	
	-- Calculate eternal brazier
	local err = processOptionalComponent(
	    totals,
	    args,
	    "eternalbrazier"
	)
	
	if err then
	    table.insert(errors, err)
	end
	
	-- Inoculation station is available only on skiffs and sloops
	if boatSize == "skiff" or boatSize == "sloop" then
	    err = processOptionalComponent(
	        totals,
	        args,
	        "inoculationstation"
	    )
	
	    if err then
	        table.insert(errors, err)
	    end
	elseif normalize(getArg(args, "inoculationstation")) == "yes" then
	    table.insert(
	        errors,
	        "Inoculation station is not available on rafts"
	    )
	end
	
	-- Calculate facilities
	local facilityErrors = processFacilities(
	    args,
	    boatSize,
	    totals
	)
	
	for _, facilityError in ipairs(facilityErrors) do
	    table.insert(errors, facilityError)
	end
	
	-- Display calculation errors or required materials.
	if #errors > 0 then
	    output = output
	        .. "\n\n'''Calculation errors'''\n"
	
	    for _, err in ipairs(errors) do
	        output = output .. "* " .. mw.text.nowiki(err) .. "\n"
	    end
	else
	    output = output
	        .. buildMaterialsTable(totals)
	end
	
	return output
end

return p