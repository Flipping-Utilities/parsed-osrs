---@diagnostic disable: duplicate-doc-alias
---@diagnostic disable: duplicate-doc-field
---@diagnostic disable: duplicate-set-field

--[[
Functools - MediaWiki Production Deployment
==========================================

Generated deployment version containing selected Functools modules.
This single-file version is optimized for MediaWiki performance.

Included modules: core, list, type, logic
Generated: 2025-06-22 20:28:47
]]

-- ======================
-- ENVIRONMENT DETECTION & UTILITIES
-- ======================

-- Compatibility layer for different Lua versions
---@diagnostic disable-next-line: deprecated
local unpack = unpack or table.unpack

local libraryUtil = require('libraryUtil')
local checkType = libraryUtil.checkType

-- ======================
-- CORE MODULE Implementation
-- ======================

---@class FunctoolsCore
local core = {}

-- ======================
-- CONFIGURATION & SHARED STATE
-- ======================

---Configuration for Functools behavior
---@class FunctoolsConfig
---@field debug_mode boolean Enable debug output
---@field warn_deprecated boolean Show deprecation warnings
core.config = {
    debug_mode = false,
    warn_deprecated = true
}

---Show deprecation warning
---@param old_name string # Deprecated function name
---@param new_name string # New function name to use
function core.deprecation_warning(old_name, new_name)
    if core.config.warn_deprecated then
        print("⚠️  Deprecation Warning: '" .. old_name .. "' is deprecated. Use '" .. new_name .. "' instead.")
    end
end

-- ======================
-- CORE COMBINATORS - Pure Functional Programming Building Blocks
-- ======================

---Identity function. I combinator. a -> a
---@generic T
---@param x T # Value to return
---@return T x # The original value
function core.id(x) return x end

---Constant function. K combinator. a -> b -> a
---@generic T, U
---@param x T # Constant value to return
---@return fun(y: U): T # Function that always returns x
function core.const(x) return function(y) return x end end

---Apply function. A combinator. (a -> b) -> a -> b
---@generic A, B
---@param f fun(x: A): B # Function to apply
---@return fun(x: A): B # Function that applies f to its argument
function core.apply(f) return function(x) return f(x) end end

---Thrush combinator. T combinator. a -> (a -> b) -> b
---@generic A, B
---@param x A # Value to pass to function
---@return fun(f: fun(x: A): B): B # Function that passes x to its argument
function core.thrush(x) return function(f) return f(x) end end

---Duplication function. W combinator. (a → a → b) → a → b
---@generic A, B
---@param f fun(x: A): fun(y: A): B # Function to apply to duplicated argument
---@return fun(x: A): B # Function that passes x twice to f
function core.join(f) return function(x) return core.c2(f)(x)(x) end end

---Flip arguments. C combinator. (a → b → c) → b → a → c
---@generic A, B, C
---@param f fun(x: A): fun(y: B): C # Function whose arguments to flip
---@return fun(y: B): fun(x: A): C # Function with flipped arguments
function core.flip(f) return function(y) return function(x) return core.c2(f)(x)(y) end end end

---Function composition. B combinator. (b → c) → (a → b) → a → c
---@generic A, B, C
---@param f fun(x: B): C # Outer function
---@return fun(g: fun(x: A): B): fun(x: A): C # Function that composes f with g
function core.comp(f) return function(g) return function(x) return f(g(x)) end end end

---Substitute combinator. S combinator. (a → b → c) → (a → b) → a → c
---@generic A, B, C
---@param f fun(x: A): fun(y: B): C # Function to apply
---@return fun(g: fun(x: A): B): fun(x: A): C # Function that applies f(x)(g(x))
function core.ap(f) return function(g) return function(x) return core.c2(f)(x)(g(x)) end end end

---Chain combinator. S_ combinator. (a → b → c) → (b → a) → b → c
---@generic A, B, C
---@param f fun(x: A): fun(y: B): C # Function to chain
---@return fun(g: fun(y: B): A): fun(y: B): C # Function that applies f(g(x))(x)
function core.chain(f) return function(g) return function(x) return core.c2(f)(g(x))(x) end end end

---Converge function. S2 combinator. (b → c → d) → (a → b) → (a → c) → a → d
---@generic A, B, C, D
---@param f fun(x: B): fun(y: C): D # Function to apply to results
---@return fun(g: fun(x: A): B): fun(h: fun(x: A): C): fun(x: A): D # Function that applies f(g(x))(h(x))
function core.lift2(f) return function(g) return function(h) return function(x) return core.c2(f)(g(x))(h(x)) end end end end

---Psi combinator. P combinator. (b → b → c) → (a → b) → a → a → c
---@generic A, B, C
---@param f fun(x: B): fun(y: B): C # Function to apply to transformed values
---@return fun(g: fun(x: A): B): fun(x: A): fun(y: A): C # Function that applies f(g(x))(g(y))
function core.on(f) return function(g) return function(x) return function(y) return core.c2(f)(g(x))(g(y)) end end end end

---Phoenix combinator - (a → b → c → d) → (a → b) → (a → c) → a → d
---@generic A, B, C, D
---@param f fun(a: A): fun(b: B): fun(c: C): D # Three-argument function
---@return fun(g: fun(a: A): B): fun(h: fun(a: A): C): fun(a: A): D # Phoenix combinator
function core.phoenix(f)
    return function(g)
        return function(h)
            return function(x)
                return core.c3(f)(x)(g(x))(h(x))
            end
        end
    end
end

---Blackbird combinator - (c → d) → (a → b → c) → a → b → d
---@generic A, B, C, D
---@param f fun(c: C): D # Unary function
---@return fun(g: fun(a: A): fun(b: B): C): fun(a: A): fun(b: B): D # Blackbird combinator
function core.blackbird(f)
    return function(g)
        return function(x)
            return function(y)
                return f(core.c2(g)(x)(y))
            end
        end
    end
end

---Fixed-point combinator (Y combinator approximation)
---@generic T, R
---@param f fun(rec: fun(x: T): R): fun(x: T): R # Function that takes its own recursive call
---@return fun(x: T): R # Fixed-point function
function core.fix(f)
    local function rec(...)
        return f(rec)(...)
    end
    return rec
end

-- ======================
-- COMBINATORS NAMESPACE
-- ======================

---@class Combinators
---@field id function Identity function
---@field const function Constant function
---@field apply function Apply function
---@field thrush function Thrush combinator
---@field join function Duplication function
---@field flip function Flip arguments
---@field comp function Function composition
---@field ap function Substitute combinator
---@field chain function Chain combinator
---@field lift2 function Converge function
---@field on function Psi combinator
---@field phoenix function Phoenix combinator
---@field blackbird function Blackbird combinator
---@field fix function Fix combinator

-- Expose combinators at top level for easy access
core.combinators = {
    id = core.id,
    const = core.const,
    apply = core.apply,
    thrush = core.thrush,
    join = core.join,
    flip = core.flip,
    comp = core.comp,
    ap = core.ap,
    chain = core.chain,
    lift2 = core.lift2,
    on = core.on,
    phoenix = core.phoenix,
    blackbird = core.blackbird,
    fix = core.fix
}

-- ======================
-- OPERATIONS
-- ======================

-- Create the ops module
local ops = {}

-- Mathematical operations

---Addition operator
---@param a number # First number
---@param b number # Second number
---@return number # Sum of a and b
function ops.add(a, b)
    checkType("add", 1, a, "number")
    checkType("add", 2, b, "number")
    return a + b
end

---Subtraction operator
---@param a number # First number
---@param b number # Second number
---@return number # Difference of a and b
function ops.sub(a, b)
    checkType("sub", 1, a, "number")
    checkType("sub", 2, b, "number")
    return a - b
end

---Multiplication operator
---@param a number # First number
---@param b number # Second number
---@return number # Product of a and b
function ops.mul(a, b)
    checkType("mul", 1, a, "number")
    checkType("mul", 2, b, "number")
    return a * b
end

---Division operator
---@param a number # First number
---@param b number # Second number
---@return number # Quotient of a and b
function ops.div(a, b)
    checkType("div", 1, a, "number")
    checkType("div", 2, b, "number")
    if b == 0 then
        error("Division by zero")
    end
    return a / b
end

---Modulo operator
---@param a number # First number
---@param b number # Second number
---@return number # Modulo of a and b
function ops.mod(a, b)
    checkType("mod", 1, a, "number")
    checkType("mod", 2, b, "number")
    if b == 0 then
        error("Modulo by zero")
    end
    return a % b
end

---Power operator (exponentiation)
---@param a number # Base
---@param b number # Exponent
---@return number # a raised to the power of b
function ops.pow(a, b)
    checkType("pow", 1, a, "number")
    checkType("pow", 2, b, "number")
    return a ^ b
end

---Negation operator
---@param a number # Number to negate
---@return number # Negative value of a
function ops.negate(a)
    checkType("negate", 1, a, "number")
    return -a
end

---Increment function
---@param a number # Number to increment
---@return number # a + 1
function ops.inc(a)
    checkType("inc", 1, a, "number")
    return a + 1
end

---Decrement function
---@param a number # Number to decrement
---@return number # a - 1
function ops.dec(a)
    checkType("dec", 1, a, "number")
    return a - 1
end

---Append function
---@param a string # String to append to
---@param b string # String to append
---@return string appended # a .. b
function ops.ap(a, b)
    checkType("ap", 1, a, "string")
    return a .. b
end

-- Comparison operations

---Equality operator
---@param a any # First value
---@param b any # Second value
---@return boolean # Whether a equals b
function ops.eq(a, b)
    return a == b
end

---Inequality operator
---@param a any # First value
---@param b any # Second value
---@return boolean # Whether a is not equal to b
function ops.neq(a, b)
    return a ~= b
end

---Greater than operator
---@param a any # First value
---@param b any # Second value
---@return boolean # Whether a is greater than b
function ops.gt(a, b)
    return a > b
end

---Less than operator
---@param a any # First value
---@param b any # Second value
---@return boolean # Whether a is less than b
function ops.lt(a, b)
    return a < b
end

---Greater than or equal operator
---@param a any # First value
---@param b any # Second value
---@return boolean # Whether a is greater than or equal to b
function ops.gte(a, b)
    return a >= b
end

---Less than or equal operator
---@param a any # First value
---@param b any # Second value
---@return boolean # Whether a is less than or equal to b
function ops.lte(a, b)
    return a <= b
end

core.ops = ops

-- ======================
-- CURRYING UTILITIES
-- ======================

---Generic curry function with performance optimizations
---@param fn function # The function to curry
---@param target_arity integer? # Optional number of arguments expected (defaults to 2)
---@return function # Curried function
function core.curry(fn, target_arity)
    -- Default to 2 arguments if not specified
    target_arity = target_arity or 2

    -- Validate inputs
    if type(fn) ~= 'function' then
        error("curry: first argument must be a function", 2)
    end
    if type(target_arity) ~= 'number' or target_arity < 1 then
        error("curry: target_arity must be a positive number", 2)
    end

    -- For small arities, use optimized versions
    if target_arity == 1 then
        return fn
    elseif target_arity == 2 then
        return function(a)
            if a == nil then
                error("curry: argument cannot be nil", 2)
            end
            return function(b)
                return fn(a, b)
            end
        end
    elseif target_arity == 3 then
        return function(a)
            if a == nil then
                error("curry: argument cannot be nil", 2)
            end
            return function(b)
                if b == nil then
                    error("curry: argument cannot be nil", 2)
                end
                return function(c)
                    return fn(a, b, c)
                end
            end
        end
    end

    -- General case for arity > 3
    local function curried_general(...)
        local current_args_count = select('#', ...)

        if current_args_count >= target_arity then
            -- All arguments provided
            if current_args_count == target_arity then
                return fn(...)
            else
                -- Too many arguments, limit to required arity
                local current_args = { ... }
                local needed_args = {}
                for i = 1, target_arity do
                    needed_args[i] = current_args[i]
                end
                return fn(unpack(needed_args))
            end
        end

        -- Handle partial application
        local collected_args = { ... }

        -- Return function that captures current args
        return function(...)
            local additional_args_count = select('#', ...)
            local additional_args = { ... }

            -- Combine current and additional arguments
            local combined_args = {}
            for i = 1, current_args_count do
                combined_args[i] = collected_args[i]
            end
            for i = 1, additional_args_count do
                combined_args[current_args_count + i] = additional_args[i]
            end

            local total_args_count = current_args_count + additional_args_count

            if total_args_count >= target_arity then
                return fn(unpack(combined_args, 1, target_arity))
            else
                return curried_general(unpack(combined_args))
            end
        end
    end

    return curried_general
end

-- Shorthand for common arity curries
core.c2 = function(fn) return core.curry(fn, 2) end
core.c3 = function(fn) return core.curry(fn, 3) end
core.c4 = function(fn) return core.curry(fn, 4) end

---Create a partial application with fixed first arguments
---@param f function # Function to partially apply
---@vararg any Arguments to fix
---@return function # Partially applied function
function core.partial(f, ...)
    local fixed_args = { ... }
    return function(...)
        local all_args = core.merge(fixed_args, { ... })
        return f(unpack(all_args))
    end
end

---Property accessor function. Gets a property from an object
---@generic T, K
---@param key K # Property key to access
---@return fun(obj: table): T # Function that gets the property from an object
function core.prop(key)
    return function(obj)
        return obj and obj[key] or nil
    end
end

-- ======================
-- FUNCTION COMPOSITION & TRANSFORMATION
-- ======================

---Pack arguments into a table
---@vararg any Arguments to pack
---@return table # Table containing the arguments and n field with count
function core.pack(...) return { n = select("#", ...), ... } end

---Generic compose with varargs
---@vararg function Functions to compose, rightmost is applied first
---@return function # Composed function
function core.compose(...)
    -- Basic validation
    local args = core.pack(...)
    for i = 1, args.n do
        if type(args[i]) ~= 'function' then
            error("compose: argument #" .. i .. " is not a function", 2)
        end
    end

    local fnchain = { ... }

    -- Create the composed function
    local function recurse(i, ...)
        if i == 1 then return fnchain[i](...) end
        return recurse(i - 1, fnchain[i](...))
    end

    return function(...)
        return recurse(#fnchain, ...)
    end
end

---Fold left with varargs
---@generic A, B
---@param f fun(acc: A): fun(x: B): A # Function to fold with
---@param init A # Initial accumulator value
---@vararg B Values to fold over
---@return A # Accumulated result
function core.foldl(f, init, ...)
    local acc = init
    local n = select("#", ...)
    for i = 1, n do
        acc = f(acc)(select(i, ...))
    end
    return acc
end

---Function composition in left-to-right (pipe) order
---@generic T, U
---@param ... fun(x: any): any[] # Functions to pipe, leftmost is applied first
---@return fun(x: T): U # Piped function
function core.pipe(...)
    local fns = { ... }
    return function(x)
        -- Use foldl to apply each function in sequence to the result
        return core.foldl(function(acc)
            return function(fn)
                return fn(acc)
            end
        end, x, unpack(fns))
    end
end

-- ======================
-- UTILITY FUNCTIONS
-- ======================

---Merge two tables (shallow copy)
---@generic T
---@param t1 T # First table
---@param t2 table? # Second table (optional)
---@return T # Merged table
function core.merge(t1, t2)
    if not t2 then return t1 end
    local result = {}
    for k, v in pairs(t1) do
        result[k] = v
    end
    for k, v in pairs(t2) do
        result[k] = v
    end
    return result
end

-- ======================
-- LIST MODULE Implementation
-- ======================

local List = {}

-- ======================
-- CORE LIST OPERATIONS
-- ======================

---Map a function over a list
---@generic T, U
---@param fn fun(x: T): U # Function to map over list elements
---@param lst T[] # List to map over
---@return U[] # Mapped list
function List.map(fn, lst)
    checkType("map", 1, fn, "function")
    checkType("map", 2, lst, "table")

    local result = {}
    for i, x in ipairs(lst) do
        result[i] = fn(x)
    end
    return result
end

---Filter a list by a predicate
---@generic T
---@param pred fun(x: T): boolean # Predicate function
---@param lst T[] # List to filter
---@return T[] # Filtered list
function List.filter(pred, lst)
    checkType("filter", 1, pred, "function")
    checkType("filter", 2, lst, "table")

    local result = {}
    for _, x in ipairs(lst) do
        if pred(x) then
            table.insert(result, x)
        end
    end
    return result
end

---Reduce a list to a single value (from left to right)
---@generic T, U
---@param fn fun(acc: U, value: T): U # Reducer function
---@param initial U # Initial accumulator value
---@param lst T[] # List to reduce
---@return U # Final accumulated value
function List.reduce(fn, initial, lst)
    checkType("reduce", 1, fn, "function")
    checkType("reduce", 3, lst, "table")

    local result = initial
    for _, value in ipairs(lst) do
        result = fn(result, value)
    end
    return result
end

-- Curried versions are now created centrally in Functools.lua

-- ======================
-- SEQUENCE OPERATIONS
-- ======================

---Take n elements from sequence
---@generic T
---@param n integer # Number of elements to take
---@param xs T[] # List to take from
---@return T[] # List with first n elements
function List.take(n, xs)
    checkType("take", 1, n, "number")
    checkType("take", 2, xs, "table")

    local result = {}
    for i = 1, math.min(n, #xs) do
        result[i] = xs[i]
    end
    return result
end

---Drop n elements from sequence
---@generic T
---@param n integer # Number of elements to drop
---@param xs T[] # List to drop from
---@return T[] # List with first n elements removed
function List.drop(n, xs)
    checkType("drop", 1, n, "number")
    checkType("drop", 2, xs, "table")

    local result = {}
    for i = n + 1, #xs do
        table.insert(result, xs[i])
    end
    return result
end

---Take elements while predicate is true
---@generic T
---@param predicate fun(x: T): boolean # Predicate function to test elements
---@param xs T[] # List to take from
---@return T[] # List with elements taken while predicate is true
function List.takeWhile(predicate, xs)
    checkType("takeWhile", 1, predicate, "function")
    checkType("takeWhile", 2, xs, "table")

    local result = {}
    for i, x in ipairs(xs) do
        if predicate(x) then
            table.insert(result, x)
        else
            break
        end
    end
    return result
end

---Drop elements while predicate is true
---@generic T
---@param predicate fun(x: T): boolean # Predicate function to test elements
---@param xs T[] # List to drop from
---@return T[] # List with elements dropped while predicate is true
function List.dropWhile(predicate, xs)
    checkType("dropWhile", 1, predicate, "function")
    checkType("dropWhile", 2, xs, "table")

    local result = {}
    local dropping = true

    for i, x in ipairs(xs) do
        if dropping and predicate(x) then
            -- Continue dropping
        else
            dropping = false
            table.insert(result, x)
        end
    end
    return result
end

-- Curried versions are now created centrally in Functools.lua

-- ======================
-- PAIRING OPERATIONS
-- ======================

---@alias Pair<A,B> {[1]: A, [2]: B}
---@alias ListLike<T> {[integer]: T}

---Zip two lists together into pairs
---@generic T, U
---@param xs ListLike<T> # First list
---@param ys ListLike<U> # Second list
---@return {[number]: {[1]: T, [2]: U}} # List of pairs
function List.zip(xs, ys)
    checkType("zip", 1, xs, "table")
    checkType("zip", 2, ys, "table")

    local limit = math.min(#xs, #ys)
    if limit == 0 then return {} end

    -- Use range and map for pure functional approach
    local indices = List.range(1, limit)

    -- Using uncurried style for clarity
    return List.map(function(i)
        return { xs[i], ys[i] }
    end, indices)
end

---Unzip an list of pairs into two lists
---@generic T, U
---@param pairs table<integer, table<1, T, 2, U>> # List of pairs
---@return T[], U[] # Two separate lists
function List.unzip(pairs)
    checkType("unzip", 1, pairs, "table")

    local first = {}
    local second = {}
    for i, pair in ipairs(pairs) do
        first[i] = pair[1]
        second[i] = pair[2]
    end
    return first, second
end

-- ======================
-- LIST PARTITIONING
-- ======================

---Create a function that partitions list based on predicate
---@generic T
---@param predicate fun(x: T): boolean # Predicate function
---@return fun(xs: T[]): T[], T[] # Function that returns matching and non-matching elements
function List.partition(predicate)
    checkType("partition", 1, predicate, "function")

    return function(xs)
        checkType("partition_fn", 1, xs, "table")

        local truthy = {}
        local falsy = {}
        for _, x in ipairs(xs) do
            if predicate(x) then
                table.insert(truthy, x)
            else
                table.insert(falsy, x)
            end
        end
        return truthy, falsy
    end
end

-- ======================
-- FLATTENING OPERATIONS
-- ======================

---Flatten nested lists (one level)
---@generic T
---@param nested_list T[][] | # T[] # List that may contain nested lists
---@return T[] # Flattened list
function List.flatten(nested_list)
    checkType("flatten", 1, nested_list, "table")

    local result = {}
    for _, item in ipairs(nested_list) do
        if type(item) == "table" and #item > 0 then
            for _, sub_item in ipairs(item) do
                table.insert(result, sub_item)
            end
        else
            table.insert(result, item)
        end
    end
    return result
end

---Deep flatten nested lists recursively
---@generic T
---@param nested_list any[] # List that may contain deeply nested lists
---@return T[] # Recursively flattened list
function List.deep_flatten(nested_list)
    checkType("deep_flatten", 1, nested_list, "table")

    local result = {}

    local function flatten_recursive(lst)
        for _, item in ipairs(lst) do
            if type(item) == "table" and #item > 0 then
                flatten_recursive(item)
            else
                table.insert(result, item)
            end
        end
    end

    flatten_recursive(nested_list)
    return result
end

-- ======================
-- ARRAY GENERATION
-- ======================

---Generate range of numbers
---@param start integer # Start value (inclusive)
---@param stop integer # Stop value (inclusive)
---@param step integer? # Step size (default 1)
---@return integer[] # List of numbers
function List.range(start, stop, step)
    checkType("range", 1, start, "number")
    checkType("range", 2, stop, "number")
    if step ~= nil then
        checkType("range", 3, step, "number")
    end

    step = step or 1
    local result = {}

    if step > 0 then
        for i = start, stop, step do
            table.insert(result, i)
        end
    elseif step < 0 then
        for i = start, stop, step do
            table.insert(result, i)
        end
    else
        error("range: step cannot be zero", 2)
    end

    return result
end

-- ======================
-- ARRAY TRANSFORMATION
-- ======================

---Reverse an list
---@generic T
---@param xs T[] # List to reverse
---@return T[] # Reversed list
function List.reverse(xs)
    checkType("reverse", 1, xs, "table")

    local result = {}
    for i = #xs, 1, -1 do
        table.insert(result, xs[i])
    end
    return result
end

---Append element to list without mutation
---@generic T
---@param lst T[] # List to append to
---@param element T # Element to append
---@return T[] # New list with element appended
function List.append(lst, element)
    checkType("append", 1, lst, "table")

    local result = {}
    for i, x in ipairs(lst) do
        result[i] = x
    end
    result[#result + 1] = element
    return result
end

-- ======================
-- SEARCH OPERATIONS
-- ======================

---Find the first element matching a predicate
---@generic T
---@param pred fun(x: T): boolean # Predicate function
---@param lst T[] # List to search
---@return T?, integer? # Matching element and its index, or nil if not found
function List.find(pred, lst)
    checkType("find", 1, pred, "function")
    checkType("find", 2, lst, "table")

    for i, v in ipairs(lst) do
        if pred(v) then
            return v, i
        end
    end

    return nil, nil
end

---Check if all elements satisfy predicate
---@generic T
---@param predicate fun(x: T): boolean # Predicate function
---@param xs T[] # List to check
---@return boolean # True if all elements satisfy predicate
function List.all(predicate, xs)
    checkType("all", 1, predicate, "function")
    checkType("all", 2, xs, "table")

    for _, x in ipairs(xs) do
        if not predicate(x) then
            return false
        end
    end
    return true
end

---Check if any element satisfies predicate
---@generic T
---@param predicate fun(x: T): boolean # Predicate function
---@param xs T[] # List to check
---@return boolean # True if any element satisfies predicate
function List.any(predicate, xs)
    checkType("any", 1, predicate, "function")
    checkType("any", 2, xs, "table")

    for _, x in ipairs(xs) do
        if predicate(x) then
            return true
        end
    end
    return false
end

-- Curried versions are now created centrally in Functools.lua

-- ======================
-- GROUPING OPERATIONS
-- ======================

---Group list elements by a key function
---@generic T, K
---@param key_fn fun(x: T): K # Function to extract grouping key
---@param xs T[] # List to group
---@return table<K, T[]> # Table mapping keys to lists of elements
function List.group_by(key_fn, xs)
    checkType("group_by", 1, key_fn, "function")
    checkType("group_by", 2, xs, "table")

    local groups = {}
    for _, x in ipairs(xs) do
        local key = key_fn(x)
        if not groups[key] then
            groups[key] = {}
        end
        table.insert(groups[key], x)
    end
    return groups
end

-- ======================
-- SIDE EFFECTS
-- ======================

---Apply function for side effects
---@generic T
---@param f fun(x: T, i?: integer): any # Function to apply (for side effects)
---@param xs T[] # List to iterate over
---@return T[] # Original list (for chaining)
function List.each(f, xs)
    checkType("each", 1, f, "function")
    checkType("each", 2, xs, "table")

    for i, x in ipairs(xs) do
        f(x, i)
    end
    return xs
end

-- ======================
-- UTILITY FUNCTIONS
-- ======================

---Check if list is empty
---@param xs any[] # List to check
---@return boolean # True if list is empty
function List.isEmpty(xs)
    checkType("isEmpty", 1, xs, "table")
    return #xs == 0
end

---Get list length
---@param xs any[] # List to measure
---@return integer # List length
function List.length(xs)
    checkType("length", 1, xs, "table")
    return #xs
end

---Get first element of list
---@generic T
---@param xs T[] # List to get first element from
---@return T|nil # First element or nil if empty
function List.head(xs)
    checkType("head", 1, xs, "table")
    return xs[1]
end

---Get last element of list
---@generic T
---@param xs T[] # List to get last element from
---@return T|nil # Last element or nil if empty
function List.last(xs)
    checkType("last", 1, xs, "table")
    return xs[#xs]
end

---Get all elements except the first
---@generic T
---@param xs T[] # List to get tail from
---@return T[] # List without first element
function List.tail(xs)
    checkType("tail", 1, xs, "table")
    return List.drop(1, xs)
end

---Get all elements except the last
---@generic T
---@param xs T[] # List to get init from
---@return T[] # List without last element
function List.init(xs)
    checkType("init", 1, xs, "table")
    return List.take(#xs - 1, xs)
end

-- ======================
-- TYPE MODULE Implementation
-- ======================

-- functools/type.lua - Type checking and validation utilities
-- Part of the modular Functools library

local type_utils = {}

-- =============================================================================
-- BASIC TYPE CHECKING
-- =============================================================================

---Check if value is nil
---@param value any # The value to check
---@return boolean # True if value is nil
function type_utils.is_nil(value)
    return value == nil
end

---Check if value is not nil
---@param value any # The value to check
---@return boolean # True if value is not nil
function type_utils.is_not_nil(value)
    return value ~= nil
end

---Check if value is a boolean
---@param value any # The value to check
---@return boolean # True if value is boolean
function type_utils.is_boolean(value)
    return type(value) == 'boolean'
end

---Check if value is a number
---@param value any # The value to check
---@return boolean # True if value is number
function type_utils.is_number(value)
    return type(value) == 'number'
end

---Check if value is a string
---@param value any # The value to check
---@return boolean # True if value is string
function type_utils.is_string(value)
    return type(value) == 'string'
end

---Check if value is a table
---@param value any # The value to check
---@return boolean # True if value is table
function type_utils.is_table(value)
    return type(value) == 'table'
end

---Check if value is a function
---@param value any # The value to check
---@return boolean # True if value is function
function type_utils.is_function(value)
    return type(value) == 'function'
end

---Check if value is a thread (coroutine)
---@param value any # The value to check
---@return boolean # True if value is thread
function type_utils.is_thread(value)
    return type(value) == 'thread'
end

---Check if value is userdata
---@param value any # The value to check
---@return boolean # True if value is userdata
function type_utils.is_userdata(value)
    return type(value) == 'userdata'
end

-- =============================================================================
-- ADVANCED TYPE CHECKING
-- =============================================================================

---Check if value is an integer
---@param value any # The value to check
---@return boolean # True if value is integer
function type_utils.is_integer(value)
    return type(value) == 'number' and math.floor(value) == value
end

---Check if value is a positive number
---@param value any # The value to check
---@return boolean # True if value is positive number
function type_utils.is_positive(value)
    return type(value) == 'number' and value > 0
end

---Check if value is a negative number
---@param value any # The value to check
---@return boolean # True if value is negative number
function type_utils.is_negative(value)
    return type(value) == 'number' and value < 0
end

---Check if value is zero
---@param value any # The value to check
---@return boolean # True if value is zero
function type_utils.is_zero(value)
    return type(value) == 'number' and value == 0
end

---Check if value is NaN
---@param value any # The value to check
---@return boolean True if value is # NaN
function type_utils.is_nan(value)
    return type(value) == 'number' and value ~= value
end

---Check if value is infinite
---@param value any # The value to check
---@return boolean # True if value is infinite
function type_utils.is_infinite(value)
    return type(value) == 'number' and (value == math.huge or value == -math.huge)
end

---Check if value is finite
---@param value any # The value to check
---@return boolean # True if value is finite
function type_utils.is_finite(value)
    return type(value) == 'number' and value ~= math.huge and value ~= -math.huge and value == value
end

-- =============================================================================
-- STRING TYPE CHECKING
-- =============================================================================

---Check if string is empty
---@param value any # The value to check
---@return boolean # True if string is empty
function type_utils.is_empty_string(value)
    return type(value) == 'string' and value == ''
end

---Check if string is non-empty
---@param value any # The value to check
---@return boolean # True if string is non-empty
function type_utils.is_non_empty_string(value)
    return type(value) == 'string' and value ~= ''
end

---Check if string contains only whitespace
---@param value any # The value to check
---@return boolean # True if string is whitespace only
function type_utils.is_whitespace(value)
    return type(value) == 'string' and value:match('^%s*$') ~= nil
end

---Check if string is alphanumeric
---@param value any # The value to check
---@return boolean # True if string is alphanumeric
function type_utils.is_alphanumeric(value)
    return type(value) == 'string' and value:match('^[%w]*$') ~= nil
end

---Check if string is alphabetic
---@param value any # The value to check
---@return boolean # True if string is alphabetic
function type_utils.is_alphabetic(value)
    return type(value) == 'string' and value:match('^[%a]*$') ~= nil
end

---Check if string is numeric
---@param value any # The value to check
---@return boolean # True if string is numeric
function type_utils.is_numeric_string(value)
    return type(value) == 'string' and tonumber(value) ~= nil
end

-- =============================================================================
-- TABLE TYPE CHECKING
-- =============================================================================

---Check if table is empty
---@param value any # The value to check
---@return boolean # True if table is empty
function type_utils.is_empty_table(value)
    if type(value) ~= 'table' then
        return false
    end
    return next(value) == nil
end

---Check if table is an list (sequential integer keys starting from 1)
---@param value any # The value to check
---@return boolean # True if table is list
function type_utils.is_list(value)
    if type(value) ~= 'table' then
        return false
    end

    local count = 0
    for k, v in pairs(value) do
        count = count + 1
        if type(k) ~= 'number' or k ~= count or math.floor(k) ~= k then
            return false
        end
    end

    return true
end

---Check if table has only string keys (dictionary-like)
---@param value any # The value to check
---@return boolean # True if table has only string keys
function type_utils.is_dictionary(value)
    if type(value) ~= 'table' then
        return false
    end

    for k, v in pairs(value) do
        if type(k) ~= 'string' then
            return false
        end
    end

    return true
end

---Check if table is sparse (has gaps in numeric indices)
---@param value any # The value to check
---@return boolean # True if table is sparse
function type_utils.is_sparse_list(value)
    if type(value) ~= 'table' then
        return false
    end

    local max_index = 0
    local count = 0

    for k, v in pairs(value) do
        if type(k) == 'number' and k > 0 and math.floor(k) == k then
            max_index = math.max(max_index, k)
            count = count + 1
        end
    end

    return max_index > count
end

-- =============================================================================
-- FUNCTION TYPE CHECKING
-- =============================================================================

---Check if function has specific arity (number of parameters)
---@param f function # The function to check
---@param arity number # Expected number of parameters
---@return boolean # True if function has expected arity
function type_utils.has_arity(f, arity)
    if type(f) ~= 'function' then
        return false
    end

    -- Use debug library if available to get parameter count
    if debug and debug.getinfo then
        local info = debug.getinfo(f, 'u')
        -- nparams not guaranteed to exist in Lua 5.1
        ---@diagnostic disable-next-line: undefined-field
        if info and info.nparams ~= nil then
            ---@diagnostic disable-next-line: undefined-field
            return info.nparams == arity
        end
    end

    -- Fallback: cannot determine arity without debug info
    return true -- Conservative approach: assume it might match
end

---Check if value is callable (function or table with __call metamethod)
---@param value any # The value to check
---@return boolean # True if value is callable
function type_utils.is_callable(value)
    if type(value) == 'function' then
        return true
    end

    if type(value) == 'table' then
        local mt = getmetatable(value)
        return mt and type(mt.__call) == 'function'
    end

    return false
end

-- =============================================================================
-- COMPOSITE TYPE CHECKING
-- =============================================================================

---Check if value matches any of the given types
---@param value any # The value to check
---@param ... string # Type names to check against
---@return boolean # True if value matches any type
function type_utils.is_any_type(value, ...)
    local value_type = type(value)
    local types = { ... }

    for _, t in ipairs(types) do
        if value_type == t then
            return true
        end
    end

    return false
end

---Check if value matches all of the given predicates
---@param value any # The value to check
---@param ... function # Predicate functions
---@return boolean # True if value matches all predicates
function type_utils.matches_all(value, ...)
    local predicates = { ... }

    for _, predicate in ipairs(predicates) do
        if not predicate(value) then
            return false
        end
    end

    return true
end

---Check if value matches any of the given predicates
---@param value any # The value to check
---@param ... function # Predicate functions
---@return boolean # True if value matches any predicate
function type_utils.matches_any(value, ...)
    local predicates = { ... }

    for _, predicate in ipairs(predicates) do
        if predicate(value) then
            return true
        end
    end

    return false
end

-- =============================================================================
-- TYPE CONVERSION UTILITIES
-- =============================================================================

---Get detailed type information
---@param value any # The value to analyze
---@return table # Type information object
function type_utils.type_info(value)
    local basic_type = type(value)
    local info = {
        basic_type = basic_type,
        is_nil = basic_type == 'nil',
        is_boolean = basic_type == 'boolean',
        is_number = basic_type == 'number',
        is_string = basic_type == 'string',
        is_table = basic_type == 'table',
        is_function = basic_type == 'function',
        is_thread = basic_type == 'thread',
        is_userdata = basic_type == 'userdata'
    }

    if basic_type == 'number' then
        info.is_integer = math.floor(value) == value
        info.is_positive = value > 0
        info.is_negative = value < 0
        info.is_zero = value == 0
        info.is_nan = value ~= value
        info.is_infinite = value == math.huge or value == -math.huge
        info.is_finite = value ~= math.huge and value ~= -math.huge and value == value
    end

    if basic_type == 'string' then
        info.length = #value
        info.is_empty = value == ''
        info.is_whitespace = value:match('^%s*$') ~= nil
        info.is_numeric = tonumber(value) ~= nil
    end

    if basic_type == 'table' then
        info.is_empty = next(value) == nil
        info.is_list = type_utils.is_list(value)
        info.is_dictionary = type_utils.is_dictionary(value)
        info.length = #value
        info.key_count = 0
        for k, v in pairs(value) do
            info.key_count = info.key_count + 1
        end
    end

    return info
end

---Create a type checker function
---@param type_name string # The type to check for
---@return function # Type checker function
function type_utils.create_type_checker(type_name)
    return function(value)
        return type(value) == type_name
    end
end

---Create a predicate that checks multiple conditions
---@param ... function # Predicate functions
---@return function # Combined predicate
function type_utils.create_compound_predicate(...)
    local predicates = { ... }
    return function(value)
        return type_utils.matches_all(value, unpack(predicates))
    end
end

-- =============================================================================
-- TYPE VALIDATION
-- =============================================================================

---Assert that value has expected type
---@param value any # The value to check
---@param expected_type string # The expected type
---@param message string|nil # Optional error message
---@return any # The value if type matches
function type_utils.assert_type(value, expected_type, message)
    local actual_type = type(value)
    if actual_type ~= expected_type then
        local msg = message or string.format("Expected %s, got %s", expected_type, actual_type)
        error(msg, 2)
    end
    return value
end

function type_utils.partial_assert(expected_type)
    return function(value)
        return type_utils.assert_type(value, expected_type)
    end
end

---Assert that value satisfies predicate
---@param value any # The value to check
---@param predicate function # The predicate function
---@param message string|nil # Optional error message
---@return any # The value if predicate passes
function type_utils.assert_predicate(value, predicate, message)
    if not predicate(value) then
        local msg = message or "Value does not satisfy predicate"
        error(msg, 2)
    end
    return value
end

function type_utils.get_type(value)
    return type(value)
end

-- ======================
-- LOGIC MODULE Implementation
-- ======================

-- functools/logic.lua - Logic operations and control flow
-- Part of the modular Functools library

local logic = {}

-- Import core utilities

-- =============================================================================
-- BASIC LOGIC OPERATIONS
-- =============================================================================

---Logical AND operation
---@param a boolean # First boolean value
---@param b boolean # Second boolean value
---@return boolean # Result of a AND b
function logic.and_op(a, b)
    return a and b
end

---Logical OR operation
---@param a boolean # First boolean value
---@param b boolean # Second boolean value
---@return boolean # Result of a OR b
function logic.or_op(a, b)
    return a or b
end

---Logical NOT operation
---@param a boolean # Boolean value
---@return boolean # Result of NOT a
function logic.not_op(a)
    return not a
end

---Logical XOR operation
---@param a boolean # First boolean value
---@param b boolean # Second boolean value
---@return boolean # Result of a XOR b
function logic.xor(a, b)
    return (a and not b) or (not a and b)
end

---Logical NAND operation
---@param a boolean # First boolean value
---@param b boolean # Second boolean value
---@return boolean # Result of NOT (a AND b)
function logic.nand(a, b)
    return not (a and b)
end

---Logical NOR operation
---@param a boolean # First boolean value
---@param b boolean # Second boolean value
---@return boolean # Result of NOT (a OR b)
function logic.nor(a, b)
    return not (a or b)
end

---Logical implication
---@param a boolean # Premise
---@param b boolean # Conclusion
---@return boolean # Result of a implies b
function logic.implies(a, b)
    return not a or b
end

---Logical equivalence (biconditional)
---@param a boolean # First boolean value
---@param b boolean # Second boolean value
---@return boolean # Result of a if and only if b
function logic.equiv(a, b)
    return (a and b) or (not a and not b)
end

-- =============================================================================
-- PREDICATE COMBINATORS
-- =============================================================================

---Combine predicates with AND logic
---@param ... function # Predicate functions
---@return function # Combined predicate that returns true if all predicates pass
function logic.all_pred(...)
    local predicates = { ... }
    return function(value)
        for _, pred in ipairs(predicates) do
            if not pred(value) then
                return false
            end
        end
        return true
    end
end

---Combine predicates with OR logic
---@param ... function # Predicate functions
---@return function # Combined predicate that returns true if any predicate passes
function logic.any_pred(...)
    local predicates = { ... }
    return function(value)
        for _, pred in ipairs(predicates) do
            if pred(value) then
                return true
            end
        end
        return false
    end
end

---Negate a predicate
---@param predicate function # The predicate to negate
---@return function # Negated predicate
function logic.not_pred(predicate)
    return function(value)
        return not predicate(value)
    end
end

---Create a predicate that checks if value equals target
---@param target any # The target value
---@return function # Predicate that checks equality
function logic.equals(target)
    return function(value)
        return value == target
    end
end

---Create a predicate that checks if value is greater than target
---@param target number # The target value
---@return function # Predicate that checks greater than
function logic.greater_than(target)
    return function(value)
        return type(value) == 'number' and value > target
    end
end

---Create a predicate that checks if value is less than target
---@param target number # The target value
---@return function # Predicate that checks less than
function logic.less_than(target)
    return function(value)
        return type(value) == 'number' and value < target
    end
end

---Create a predicate that checks if value is between min and max
---@param min number # Minimum value (inclusive)
---@param max number # Maximum value (inclusive)
---@return function # Predicate that checks range
function logic.between(min, max)
    return function(value)
        return type(value) == 'number' and value >= min and value <= max
    end
end

-- =============================================================================
-- CONDITIONAL OPERATIONS
-- =============================================================================

---Conditional execution: if predicate is true, apply function to value, otherwise return value unchanged
---@generic T
---@param pred fun(x: T): boolean # Predicate function
---@param fn fun(x: T): T # Function to apply when predicate is true
---@return fun(x: T): T # Function that conditionally applies fn
function logic.when(pred, fn)
    return function(x)
        if pred(x) then
            return fn(x)
        else
            return x
        end
    end
end

---Conditional execution: if predicate is false, apply function to value, otherwise return value unchanged
---@generic T
---@param pred fun(x: T): boolean # Predicate function
---@param fn fun(x: T): T # Function to apply when predicate is false
---@return fun(x: T): T # Function that conditionally applies fn
function logic.unless(pred, fn)
    return function(x)
        if not pred(x) then
            return fn(x)
        else
            return x
        end
    end
end

---Conditional expression (ternary operator)
---@param condition boolean # The condition to test
---@param true_value any # Value to return if condition is true
---@param false_value any # Value to return if condition is false
---@return any # The selected value
function logic.if_else(condition, true_value, false_value)
    if condition then
        return true_value
    else
        return false_value
    end
end

---Lazy conditional expression with functions
---@param condition boolean # The condition to test
---@param true_fn function # Function to call if condition is true
---@param false_fn function # Function to call if condition is false
---@return any # The result of the selected function
function logic.if_else_lazy(condition, true_fn, false_fn)
    if condition then
        return true_fn()
    else
        return false_fn()
    end
end

---Multiple condition checking (like switch/case)
---@param value any # The value to test
---@param cases table # List of {condition, result} pairs
---@param default any # Default value if no cases match
---@return any # The result of the first matching case or default
function logic.switch(value, cases, default)
    for _, case in ipairs(cases) do
        local condition, result = case[1], case[2]
        if type(condition) == 'function' then
            if condition(value) then
                return type(result) == 'function' and result(value) or result
            end
        else
            if value == condition then
                return type(result) == 'function' and result(value) or result
            end
        end
    end
    return type(default) == 'function' and default(value) or default
end

---Guard clauses pattern
---@param value any # The input value
---@param guards table # List of {predicate, action} pairs
---@return any # Result of first matching guard or input value
function logic.guard(value, guards)
    for _, guard_pair in ipairs(guards) do
        local predicate, action = guard_pair[1], guard_pair[2]
        if predicate(value) then
            return type(action) == 'function' and action(value) or action
        end
    end
    return value
end

-- =============================================================================
-- BOOLEAN UTILITIES
-- =============================================================================

---Convert any value to boolean using JavaScript-like truthiness
---@param value any # The value to convert
---@return boolean # The boolean representation
function logic.to_bool(value)
    if value == nil or value == false then
        return false
    elseif type(value) == 'number' and value == 0 then
        return false
    elseif type(value) == 'string' and value == '' then
        return false
    else
        return true
    end
end

---Check if value is truthy
---@param value any # The value to check
---@return boolean # True if value is truthy
function logic.is_truthy(value)
    return logic.to_bool(value)
end

---Check if value is falsy
---@param value any # The value to check
---@return boolean # True if value is falsy
function logic.is_falsy(value)
    return not logic.to_bool(value)
end

---Default value for falsy inputs
---@param default any # The default value
---@param value any # The input value
---@return any # The value if truthy, otherwise default
function logic.default_for_falsy(default, value)
    return logic.is_truthy(value) and value or default
end

-- =============================================================================
-- QUANTIFIERS
-- =============================================================================

---Universal quantifier - check if all elements satisfy predicate
---@param predicate function # The predicate to test
---@param collection table # The collection to test
---@return boolean # True if all elements satisfy predicate
function logic.for_all(predicate, collection)
    for _, value in pairs(collection) do
        if not predicate(value) then
            return false
        end
    end
    return true
end

---Existential quantifier - check if any element satisfies predicate
---@param predicate function # The predicate to test
---@param collection table # The collection to test
---@return boolean # True if any element satisfies predicate
function logic.exists(predicate, collection)
    for _, value in pairs(collection) do
        if predicate(value) then
            return true
        end
    end
    return false
end

---Count elements that satisfy predicate
---@param predicate function # The predicate to test
---@param collection table # The collection to test
---@return number # Count of elements satisfying predicate
function logic.count_where(predicate, collection)
    local count = 0
    for _, value in pairs(collection) do
        if predicate(value) then
            count = count + 1
        end
    end
    return count
end

---Unique existential quantifier - exactly one element satisfies predicate
---@param predicate function # The predicate to test
---@param collection table # The collection to test
---@return boolean # True if exactly one element satisfies predicate
function logic.exists_unique(predicate, collection)
    return logic.count_where(predicate, collection) == 1
end

-- =============================================================================
-- SHORT-CIRCUIT EVALUATION
-- =============================================================================

---Short-circuit AND evaluation with functions
---@param ... function # Functions to evaluate
---@return boolean # True if all functions return truthy values
function logic.and_lazy(...)
    local functions = { ... }
    for _, fn in ipairs(functions) do
        if not logic.is_truthy(fn()) then
            return false
        end
    end
    return true
end

---Short-circuit OR evaluation with functions
---@param ... function # Functions to evaluate
---@return boolean # True if any function returns truthy value
function logic.or_lazy(...)
    local functions = { ... }
    for _, fn in ipairs(functions) do
        if logic.is_truthy(fn()) then
            return true
        end
    end
    return false
end

---First truthy value from lazy evaluation
---@param ... function # Functions to evaluate
---@return any # First truthy result or nil
function logic.first_truthy(...)
    local functions = { ... }
    for _, fn in ipairs(functions) do
        local result = fn()
        if logic.is_truthy(result) then
            return result
        end
    end
    return nil
end

---First falsy value from lazy evaluation
---@param ... function # Functions to evaluate
---@return any # First falsy result or nil
function logic.first_falsy(...)
    local functions = { ... }
    for _, fn in ipairs(functions) do
        local result = fn()
        if logic.is_falsy(result) then
            return result
        end
    end
    return nil
end

-- =============================================================================
-- LOGIC MODULE INTERFACE
-- =============================================================================

-- Export all functions for use by main Functools module
logic._exported_functions = {
    -- Basic logic operations
    'and_op', 'or_op', 'not_op', 'xor', 'nand', 'nor', 'implies', 'equiv',

    -- Predicate combinators
    'all_pred', 'any_pred', 'not_pred', 'equals', 'greater_than', 'less_than', 'between',

    -- Conditional operations
    'if_else', 'if_else_lazy', 'switch', 'guard',

    -- Boolean utilities
    'to_bool', 'is_truthy', 'is_falsy', 'default_for_falsy',

    -- Quantifiers
    'for_all', 'exists', 'count_where', 'exists_unique',

    -- Short-circuit evaluation
    'and_lazy', 'or_lazy', 'first_truthy', 'first_falsy'
}


-- ======================
-- MAIN FUNCTOOLS INTERFACE
-- ======================

local func = {}

-- Import core functions to main namespace
for k, v in pairs(core) do func[k] = v end
func.fn = core -- Also available under fn namespace

func.list = List
func.type = type_utils
func.logic = logic

return func