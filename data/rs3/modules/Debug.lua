local Debug = {}

-- Localise some global functions to improve performance and to make sure we use
-- the untracked version inside the profiler functions
local print = mw.log
local type = type
local error = error
local next = next
local setmetatable = setmetatable
local getmetatable = getmetatable
local table = {
    concat = table.concat,
    sort = table.sort,
    insert = table.insert
}
local string = {
    lower = string.lower,
    format = string.format,
    rep = string.rep,
    match = string.match,
    gsub = string.gsub,
    reverse = string.reverse
}
local getCurrentFrame = mw.getCurrentFrame
local newTitleObj = mw.title.new
local clock = os.clock

local pairs = function(t)
    local f = function(t, k)
        local nextKey, nextVal = next(t, k)
        return nextKey, nextVal
    end
    return f, t, nil
end

local ipairs = function(t)
    local f = function(t, k)
        local val = t[k+1]
        if val ~= nil then
            return k+1, val
        end
    end
    return f, t, 0
end

---------------------------------
----- Create a frame object -----
---------------------------------

function Debug.makeFrame(t)
    local frame = getCurrentFrame():newChild(t)

    frame.getParent = function() return frame end
    mw.getCurrentFrame = function() return frame end

    if t.title then
    	local titleObj = newTitleObj(t.title)
    	mw.title.getCurrentTitle = function() return titleObj end
    end

    return frame
end

-------------------------------------
----- Function profiler section -----
-------------------------------------

Debug.__index = Debug

--[[
    Return a new profiler object
--]]
function Debug.newProfiler(type)
    local obj = {
        originalFunctions = {},
        setHookErrorDepth = 2,
        callStack = {
            -- Keep sepperate tables each storing a part of the callstack info. This is more efficient than initializing
            -- a new table with a name-startTime pair for each function call
            funcName = { [0]="" }, -- Name of the called function
            startTime = {}, -- Start time of the function
            profilerSelfTime = { [0]=0 }, -- Time spend inside functions of the profiler class
            childTime = { [0]=0 },
            index = 0
        },
        functionTimes = {},
        callStackLog = {    -- This table will only be used if the profiler is used in "callstack" mode
            funcName = {},
            funcTime = {},
            funcDept = {},
            index = 0
        }
    }

    type = type or "time"
    if type == "time" then
        obj.profilerType = 1    -- Using numbers instead of stings for type since it is faster to compare numbers than strings
    elseif type == "callstack" then
        obj.profilerType = 2
    else
        error("Profiler type must be either 'time' or 'callstack'", 2)
    end

    -- Set metatable to functionTimes table to create a prototype value in case a key is accessed that does not exist yet
    setmetatable(
        obj.functionTimes,
        {
            __index = function(t, key)
                t[key] = {
                    callCount = 0,
                    selfTime = { 0 }, -- Table to keep track of recursive self times
                    childTime = 0,
                    childTimeSource = {},
                    recursionDepth = 0,
                }
                return t[key]
            end
        }
    )

    -- Set a value for the parent of the top most function (index 1) so we don't need to check each function call if it has a parent
    obj.callStack.profilerSelfTime[0] = 0
    obj.callStack.funcName[0] = ""

    setmetatable(obj, Debug)
    return obj
end

function Debug:flush()
    self.callStack = {
        funcName = { [0]="" },
        startTime = {},
        profilerSelfTime = { [0]=0 },
        childTime = { [0]=0 },
        index = 0
    }
    self.functionTimes = setmetatable({}, getmetatable(self.functionTimes))
    self.callStackLog = {
        funcName = {},
        funcTime = {},
        funcDept = {},
        index = 0
    }
end


--[[
    Setup a function reasy for tacking
    -- func : the function to be tracked
    -- name : a name to represent this function, usually this is the same as the name of the function itself

    Example:
        local profiler = Debug:newProfiler()
        func1 = profiler:setHook(func1, 'func1')
--]]
function Debug:setHook(func, name)
    if self.originalFunctions[name] or name == "" then
        -- Dynamic error depth to make sure the error points to the correct calling
        -- location since this function can be called both direct and indirect
        error("Function name '" .. name .. "' is already in use", self.setHookErrorDepth)
    end

    if self.checkIfExluded(func) then
        error("Function '" .. name .. "' is exluded from profiling to prevent infinite loops", self.setHookErrorDepth)
    end

    self.originalFunctions[name] = func

    local timeStart = self.timeStart
    local timeStop = self.timeStop
    return function(...)
        -- THIS FUNCTION IS TIME CRITICAL, EDIT WITH CARE
        timeStart(self, name)
        --[[
            Pass the return values of 'func' to 'self:timeStop' so we don't need to use a variable to temporarialy store
            the values. This is much more efficient than doing the following:

            self:timeStart(name)
            local temp = {func(...)}
            self:timeStop(name)
            return table.unpack(temp)
        --]]
        return timeStop(self, name, true, func(...))
    end
end


--[[
    Quickly set hooks to multiple functions stored in tables
    -- t : a table containg tables the functions to be tracked
        table
            ["table"] = name of the table to query for functions, use _G for globale functions
            ["tname"] = optional name of the table to make the report easier to read
            ["R"] = boolean, if true recursively hook all functions in the given table and its sub tables
            [1] = function name as a string, if no names given it will track all functions in ["table"]
            [2] = another function name
            ...
        table
            ...

    Examples:
        local profiler = Debug:newProfiler()
        -- Track the global function func1 and the functions func2 and func3 stored in table p
        profiler:setHooks{{table = _G, "func1"}, {table = p, "func2", "func3"}}

        -- Track all functions strored in table p
        profiler:setHooks{{table = p}}

        -- Track all global functions (including all functions from the libraries)
        profiler:setHooks{{table = _G, R = true}}

    This function can not be used for local functions, use Debug:setHook instead
--]]
function Debug:setHooks(t)
    if type(t) ~= "table" and type(t[1]) ~= "table" then
        error("Input must be a table containing tables", 2)
    end

    self.setHookErrorDepth = 3
    for i, group in ipairs(t) do
        group.table = group.table or group.t
        group.tname = group.tname or group.n

        -- Check if the given table is indead a table
        if type(group.table) ~= "table" then
            if group.tname then
                error("'" .. group.tname .. "' is not a table", 2)
            else
                error("Input " .. i .. " is not a table", 2)
            end
        end

        if group.R or group.r then
            -- Recusively track all functions in the given table
            local seen = { [t]=true }
            local function hookAll(t, name)
                for key, value in pairs(t) do
                    local fullName = (name and (name .. ".") or "") .. key  -- Only add a dot if the name has a prefix
                    if type(value) == "function" and not self.checkIfExluded(value) and not self.originalFunctions[fullName] then
                        t[key] = self:setHook(value, fullName)
                    elseif type(value) == "table" and not seen[value] and not self.checkIfExluded(value) then
                        seen[value] = true
                        hookAll(value, fullName)
                    end
                end
            end
            hookAll(group.table, group.tname)
        elseif #group == 0 then
            -- Find all functions in the given table and track them
            for funcName, func in pairs(group.table) do
                local fullName = (group.tname and (group.tname .. ".") or "") .. funcName
                if type(func) == "function" and not self.checkIfExluded(func) and not self.originalFunctions[fullName] then
                    group.table[funcName] =
                        self:setHook(group.table[funcName], fullName)
                end
            end
        else
            -- Track all named functions
            for _, funcName in ipairs(group) do
                if type(group.table[funcName]) == "function" then
                    if self.checkIfExluded(group.table[funcName]) then
                        error("Function '" .. funcName .. "' is exluded from profiling to prevent infinite loops", 2)
                    end
                    group.table[funcName] =
                        self:setHook(group.table[funcName], (group.tname and (group.tname .. ".") or "") .. funcName)
                else
                    error("No function '" .. funcName .. "' found in the given table", 2)
                end
            end
        end
    end
    self.setHookErrorDepth = 2
end


--[[
    Return back the original function that was linked to a name
    -- name : a string of the function name to return

    Example:
        -- Return the function that we originally had hooded with "func1 = profiler:setHook(func1, 'func1')"
        func1 = profiler:removeHook("func1")
]]
function Debug:removeHook(name)
    local func = self.originalFunctions[name]
    if not func then
        error("Unknown function name '" .. name .. "'", 2)
    end
    self.originalFunctions[name] = nil
    return func
end


function Debug:timeStart(name)
    -- THIS FUNCTION IS TIME CRITICAL, EDIT WITH CARE
    local startTime = clock()

    -- Localise some table queries to improve performance
    local callStack = self.callStack
    local profilerSelfTime = callStack.profilerSelfTime
    local childTimes = callStack.childTime
    local parentCallStackIndex = callStack.index
    local callStackIndex = parentCallStackIndex + 1
    local selfFunctionTimes = self.functionTimes[name]
    local recursionDepth = selfFunctionTimes.recursionDepth + 1

    selfFunctionTimes.callCount = selfFunctionTimes.callCount + 1
    selfFunctionTimes.recursionDepth = recursionDepth
    selfFunctionTimes.selfTime[recursionDepth + 1] = 0

    callStack.index = callStackIndex
    callStack.funcName[callStackIndex] = name
    profilerSelfTime[callStackIndex] = 0
    childTimes[callStackIndex] = 0

    -- The time spend inside this function has to be substracted from the runtime of the previous function in the stack
    profilerSelfTime[parentCallStackIndex] = profilerSelfTime[parentCallStackIndex] - startTime + clock()
    callStack.startTime[callStackIndex] = clock()
end


function Debug:timeStop(name, noError, ...)
    -- THIS FUNCTION IS TIME CRITICAL, EDIT WITH CARE
    local endTime = clock()

    -- Localise some table queries to improve performance
    local callStack = self.callStack
    local profilerSelfTime = callStack.profilerSelfTime
    local callStackIndex = callStack.index
    local parentCallStackIndex = callStackIndex - 1
    local startTime = callStack.startTime[callStackIndex]
    local currentFunctionTime = endTime - startTime - profilerSelfTime[callStackIndex]
    local callStackFuncName = callStack.funcName

    if name ~= callStackFuncName[callStackIndex] then
        if name == 'pcall' then
            while callStackFuncName[callStackIndex] ~= 'pcall' do
            	self:timeStop(callStackFuncName[callStackIndex], false)
            	callStackIndex = callStackIndex - 1
            end

            parentCallStackIndex = callStackIndex - 1
            currentFunctionTime = clock() - callStack.startTime[callStackIndex] - profilerSelfTime[callStackIndex]
        else
            error("Missing 'profiler:timeStart(" .. name .. ")' or 'profiler:timeStop(" .. callStackFuncName[callStackIndex] .. ")'")
        end
    end

    if self.profilerType == 1 then
        local functionTimes = self.functionTimes
        local selfFunctionTimes = functionTimes[name]
        local childTimes = callStack.childTime
        local childTime = childTimes[callStackIndex]
        local parentFuncName = callStackFuncName[parentCallStackIndex]
        local parentChildTimeSource = functionTimes[parentFuncName].childTimeSource
        local recursionDepth = selfFunctionTimes.recursionDepth
        local selfTime = currentFunctionTime - childTime
        local recursiveSelfTime = selfFunctionTimes.selfTime[recursionDepth + 1]

        selfFunctionTimes.selfTime[recursionDepth] = selfFunctionTimes.selfTime[recursionDepth] + selfTime + recursiveSelfTime
        if recursionDepth == 1 then
            selfFunctionTimes.childTime = selfFunctionTimes.childTime + childTime - recursiveSelfTime
        end
        if parentFuncName ~= name then
            parentChildTimeSource[name] = (parentChildTimeSource[name] or 0) + currentFunctionTime
        end
        selfFunctionTimes.recursionDepth = recursionDepth - 1
        childTimes[parentCallStackIndex] = childTimes[parentCallStackIndex] + currentFunctionTime
    else
        local callStackLog = self.callStackLog
        local callStackLogIndex = callStackLog.index + 1

        callStackLog.index = callStackLogIndex
        callStackLog.funcName[callStackLogIndex] = name
        callStackLog.funcDept[callStackLogIndex] = callStackIndex
        callStackLog.funcTime[callStackLog.index] = noError and currentFunctionTime or 'Error'
    end

    -- Decrement callStack index
    callStack.index = parentCallStackIndex

    -- Add own profiler self time + time spend inside this function to parent profilerSelfTime
    profilerSelfTime[parentCallStackIndex] = profilerSelfTime[parentCallStackIndex] + profilerSelfTime[callStackIndex] - endTime + clock()

    return ...
end


function Debug:report(sortOrder)
    if self.profilerType == 1 then
        print(self:generateTimingList(sortOrder))
        print('\n')
    elseif self.profilerType == 2 then
        print(self:generateCallstackLog())
        print('\n')
    end
end


local function sortResult(sortOrder, functionTimes)
    local sortedKeys = {}

    for name, data in pairs(functionTimes) do
        data.totalTime = data.selfTime[1] + data.childTime
        if name ~= "" and data.callCount > 0 then
            table.insert(sortedKeys, name)
        end
    end

    if sortOrder == "time" or sortOrder == "totaltime" then
        sortFunction = function(upper, lower)
            return functionTimes[lower].totalTime < functionTimes[upper].totalTime
        end
    elseif sortOrder == "selftime" then
        sortFunction = function(upper, lower)
            return functionTimes[lower].selfTime[1] < functionTimes[upper].selfTime[1]
        end
    elseif sortOrder == "childtime" then
        sortFunction = function(upper, lower)
            return functionTimes[lower].childTime < functionTimes[upper].childTime
        end
    elseif sortOrder == "count" or sortOrder == "call count" then
        sortFunction = function(upper, lower)
            return functionTimes[lower].callCount < functionTimes[upper].callCount
        end
    else
        -- Sort by name
        sortFunction = function(lower, upper)
            return (string.lower(lower) < string.lower(upper))
        end
    end

    table.sort(sortedKeys, sortFunction)

    return sortedKeys
end

local function sortChildTimeSource(childTimes)
    local keys = {}

    for k in pairs(childTimes) do
        table.insert(keys, k)
    end

    local function sortFunc(lhs, rhs)
        return childTimes[lhs] > childTimes[rhs]
    end

    table.sort(keys, sortFunc)

    return keys
end

local function formatFloat(num)
    num = string.format('%1.6f', num)
    local int, dec = string.match(num, '^(%d-).(%d*)$')
    int = string.reverse(int)
    int = string.gsub(int, '%d%d%d', '%0,')
    int = string.reverse(int)
    int = string.gsub(int, '^,', '')
    dec = string.gsub(dec, '%d%d%d', '%0 ')
    dec = string.gsub(dec, ',$', '')
    return int .. '.' .. dec
end

local function formatInt(num)
    num = string.format('%d', num)
    num = string.reverse(num)
    num = string.gsub(num, '%d%d%d', '%0,')
    num = string.reverse(num)
    num = string.gsub(num, '^,', '')
    return num
end


--[[
    Return a string with the report of all tracked functions
    -- sortOrder : optional. Define the order of the report, supported values are
        -- name (default if nothing is passed)
        -- time or totaltime
        -- selftime
        -- childtime
]]
function Debug:generateTimingList(sortOrder)
    sortOrder = string.lower(sortOrder or "")
    local sortedKeys = sortResult(sortOrder, self.functionTimes)
    local report = {}
    local totalCallCount = 0

    for _, key in ipairs(sortedKeys) do
        local values = self.functionTimes[key]
        local childTimeSourceKeys = sortChildTimeSource(values.childTimeSource)
        totalCallCount = totalCallCount + values.callCount
        table.insert(report, key)
        table.insert(report, string.format("    Call count:     %s",
            formatInt(values.callCount)))
        table.insert(report, string.format("    Total time:     %s",
            formatFloat(values.totalTime)))
        table.insert(report, string.format("    Self time:      %s (%.1f%%)",
            formatFloat(values.selfTime[1]),
            values.selfTime[1] / values.totalTime * 100))
        table.insert(report, string.format("    Child time:     %s (%.1f%%)",
            formatFloat(values.childTime),
            values.childTime / values.totalTime * 100))
        table.insert(report, string.format("    Avg total time: %s",
            formatFloat(values.totalTime / values.callCount)))
        table.insert(report, string.format("    Avg self time:  %s",
            formatFloat(values.selfTime[1] / values.callCount)))
        for i = 1, math.min(#childTimeSourceKeys, 2) do
            table.insert(report, string.format("    ↳ %s (%.1f%%)",
                childTimeSourceKeys[i],
                values.childTimeSource[childTimeSourceKeys[i]] / values.totalTime * 100))
        end
        table.insert(report, "")
    end
    table.insert(report, string.format("Total function call count: %s", formatInt(totalCallCount)))
    table.insert(report, string.format("Profiler self time: %s", formatFloat(self.callStack.profilerSelfTime[0])))

    return table.concat(report, "\n")
end


function Debug:generateCallstackLog()
    local report = {}
    local csl = self.callStackLog
    local length = #self.callStackLog.funcName
    local totalCallCount = 0
    local highestFuncCallDepth = 0

    local indexMap = {}
    local currentDept = 0
    local prevDepth = 1
    local offset = 0
    local reportIndex = 1
    local formatStr
    for i = 1, length do
        currentDept = csl.funcDept[i]

        if currentDept > highestFuncCallDepth then
            highestFuncCallDepth = currentDept
        end

        if currentDept > prevDepth then
            for j = prevDepth, currentDept-1 do
                indexMap[j] = i + offset
                offset = offset + 1
            end
            reportIndex = i + offset
        elseif currentDept < prevDepth then
            offset = offset - 1
            reportIndex = indexMap[currentDept]
        else
            reportIndex = i + offset
        end

        local splitchar = ""
        if currentDept > 1 then
            if csl.funcDept[i+1] < currentDept then
                splitchar = "└─ "
            else
                splitchar = "├─ "
            end
        end

        if type(csl.funcTime[i]) == 'string' then
        	formatStr = "%s%s%s - %s"
        else
        	formatStr = "%s%s%s - %1.6f"
        end

        report[reportIndex] = string.format(
            formatStr,
            string.rep("│   ", currentDept - 2),
            splitchar,
            csl.funcName[i],
            csl.funcTime[i]
        )

        prevDepth = currentDept
    end

    table.insert(report, "")
    table.insert(report, string.format("Total function call count: %d", length))
    table.insert(report, string.format("Highest function call depth: %d", highestFuncCallDepth))
    table.insert(report, string.format("Profiler self time: %1.5f", self.callStack.profilerSelfTime[0]))

    return table.concat(report, "\n")
end


function Debug.checkIfExluded(item)
    if type(item) == "function" then
        for i = 1, #Debug.excludedFunctions do
            if Debug.excludedFunctions[i] == item then
                return true
            end
        end
    else
        for i = 1, #Debug.excludedTables do
            if Debug.excludedTables[i] == item then
                return true
            end
        end
    end

    return false
end


-- List of functions exluded from profiling to prevent infinite loops
Debug.excludedFunctions = {
    Debug.newProfiler,
    Debug.setHook,
    Debug.setHooks,
    Debug.timeStart,
    Debug.timeStop,
    Debug.removeHook,
    Debug.report,
    Debug.generateTimingList,
    Debug.generateCallstackLog,
    Debug.checkIfExluded,
    Debug.flush
}
Debug.excludedTables = {
    _G, 		-- Needed when setting hooks recursively because _G links to itself
    _G.package, -- Same as for _G
    _G.mw.site,
    Debug,
    Debug.excludedFunctions,
    Debug.excludedTables,
    debug
}

return Debug