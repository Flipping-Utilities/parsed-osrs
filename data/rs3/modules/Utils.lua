-- Ordered table iterator, allow to iterate on the natural order of the keys of a
-- table.

local p = {}

local function genOrderedIndex(t)
	mw.log("genOrderedIndex: " .. tostring(t))
    local orderedIndex = {}
    for key in pairs(t) do
        table.insert(orderedIndex, key)
    end
    table.sort(orderedIndex)
    return orderedIndex
end

local orderedIndexes = setmetatable({}, {
	__mode = "k",
	__index = function(t, k)
		local orderedIndex = genOrderedIndex(k);
		t[k] = orderedIndex;
		return orderedIndex;
	end,
});

local function orderedNext(t, state)
    -- Equivalent of the next function, but returns the keys in the alphabetic
    -- order. We use a temporary ordered key table that is stored in the
    -- table being iterated.

	local orderedIndex = orderedIndexes[t];

    local key = nil
    --print("orderedNext: state = "..tostring(state) )
    if state == nil then
        -- the first time, generate the index
        key = orderedIndex[1]
    else
        -- fetch the next value
        for i = 1, #orderedIndex do
            if orderedIndex[i] == state then
                key = orderedIndex[i + 1]
                break
            end
        end
    end

    if key then
        return key, t[key]
    end

    return nil
end

function p.opairs(t)
    -- Equivalent of the pairs() function on tables. Allows to iterate
    -- in order
    return orderedNext, t, nil
end

return p