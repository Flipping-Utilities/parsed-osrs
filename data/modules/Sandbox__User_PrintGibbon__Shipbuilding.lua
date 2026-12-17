-- <nowiki>
local boat = {
	size = 'a',
	hull = 'b',
	helm = 'c',
	mast = 'd',
	keel = 'e',
}

local function boat( size )
    local numplus1 = num + 1
    return numplus1
end

mw.log( boat( 10 ) ) --> 11



--[=[
local data = mw.loadData("Module:Sandbox/User:PrintGibbon/Shipbuilding/data")

-- Add the materials from a component to the running totals.
local function addMaterials(totals, materials)
    for item, quantity in pairs(materials or {}) do
        totals[item] = (totals[item] or 0) + quantity
    end
end

-- Add a selected hull to the material totals.
local function addHull(totals, boatSize, hullName)
    local boatHulls = data.hulls[boatSize]

    if not boatHulls then
        return false, "Invalid boat size."
    end

    local hull = boatHulls[hullName]

    if not hull then
        return false, "Invalid hull selection."
    end

    addMaterials(totals, hull.materials)

    return true
end

-- Build the calculation result.
function p.calculate(frame)
    local args = frame.args

    local totals = {
        materials = {},
        requirements = {},
    }

    local boatSize = args.boatSize
    local hullName = args.hull

    local success, err = addHull(
        totals.materials,
        boatSize,
        hullName
    )

    if not success then
        return mw.text.jsonEncode({
            success = false,
            error = err,
        })
    end

    return mw.text.jsonEncode({
        success = true,
        materials = totals.materials,
        requirements = totals.requirements,
    })
end
return p
]=]
-- </nowiki>