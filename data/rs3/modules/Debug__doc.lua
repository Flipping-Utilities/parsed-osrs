{{Documentation}}
==makeframe==
This function creates a frame object with the given title and args. It's use is to enable us to call a function from the lua console that would normally be called using <code><nowiki>{{#invoke:}}</nowiki></code>. 
Example we want to test [[Module:Currency]] as if it was called from the page [[Rune dagge]] like this {{T|Coins|5+5}}. We would do so by pasting the following code in the lua console of [[Module:Currency]]
<syntaxhighlight lang="lua">
local frame = require("Module:Debug").makeFrame{title = "Rune dagger", args = {"5+5"}}
print(p.coins(frame))
</syntaxhighlight>
Notice how the value in ''args'' is a string, this is because all values through <code><nowiki>{{#invoke:}}</nowiki></code> are always string so even if we want to test {{T|Coins|500}} we would do so by writing <code>args = {"500"}</code>.
Testing named parameters is the same eg. <code>args = {amount="500"}</code>

==Function profiler==
The following set of functions allow you to measure the total time that is spend inside a function and its child functions, it also will count the total amount a function is called.

===New profiler object===
Creating a new profiler object is very simpel.
<syntaxhighlight lang="lua">
local debug = require("Module:Debug")
local profiler = debug.newProfiler()
</syntaxhighlight>

===Setting function hooks===
====For a single function====
The function <code>Debug:setHook(func, name)</code> will return a new function which behaves the same as the input function <code>func</code> with the addition that it will call the
profiler when to start and stop timing. The function <code>func</code> has to be initialized before you can set a hook on it so <code>Debug:setHook(func, name)</code> should always 
be called somewhere '''under''' the function you want to profile.

Parameters:
* <code>func</code> - The function to set a hook on.
* <code>name</code> - A name to give to the function, this is the name that will be printed in the report.

Usage:
<syntaxhighlight lang="lua">
function func1()    -- global function
    ...
end

local function func2()  -- local function
    ...
end

local p = {}
function p.func3()  -- function stored in a table
    ...
end

func1 = profiler:setHook(func1, "func1")
func2 = profiler:setHook(func2, "func2")
p.func3 = profiler:setHook(p.func3, "p.func3")
</syntaxhighlight>

====For multiple functions stored in a table====
There is a shortcut to hook multiple functions stored in a table (this includes global functions and all standard library functions since those are all stored in the table <code>_G</code>)
using the function <code>Debug:setHooks(t)</code>. Local functions are not stored in a table and can not be hooked using this, use the above function instead.

Parameters:<br>
Param <code>t</code> is a table with the following structure:
<pre>
t
├── table
│   ├── ["table"] Or ["t"] - the table to query for functions, use _G for globale functions
│   ├── ["tname"] Or ["n"] - optional name of the table to make the report easier to read
│   ├── ["R"] Or ["r"] - optional boolean, if true recursively hook all functions in the given table and its sub tables
│   ├── [1] - function name as a string, if no names given it will track all functions in ["table"]
│   ├── [2] - another function name
│   └── ...
├── table
│   └── ...
</pre>
If no function names are given then all top level function in the given table will be hooked, if the param <code>R = true</code>
is set it will recursively hook all functions in the given table and its sub tables.

Examples:<br>
Hook the global functions <code>func1</code> and <code>func2</code> and a function <code>func3</code> which is stored in the table <code>p</code>:
<syntaxhighlight lang="lua">
profiler:setHooks{{table = _G, "func1", "func2"}, {table = p, tname = "p", "func3"}}
</syntaxhighlight>
Hook all functions stored in the table <code>p</code> but not any function stored in its sub tables:
<syntaxhighlight lang="lua">
profiler:setHooks{{table = p, tname = "p"}}
</syntaxhighlight>
Recursively hook all global functions including all standard libraries:
<syntaxhighlight lang="lua">
profiler:setHooks{{table = _G, R = true}}
</syntaxhighlight>

====Custom sections====
It is also possible to create a custom section using the functions <code>Debug:timeStart(name)</code> and <code>Debug:timeStop(name)</code>.
This can be useful in case you want to time a ''for'' or ''while'' loop.
<code>Debug:timeStart(name)</code> and <code>Debug:timeStop(name)</code> should always be used as balanced pairs with the same name.

Example:<br>
Create a custom section to profile a for loop inside a function:
<syntaxhighlight lang="lua">
function p.main(frame)
    ...
    profiler:timeStart("for loop 1")
    for i = 1, 1000 do
        ...
    end
    profiler:timeStop("for loop 1")
    ...
end
</syntaxhighlight>

===Printing the report===
Creating a report is as simple as calling the function <code>Debug:report(order)</code>, this will print the report to the console. Creating a report does not stop the profiler, it simply 
returns what it has measured up until that point.

The optional <code>order</code> parameter accept the following string values:
* nil/empty - Sorted by function names.
* <code>"time"</code> or <code>"totaltime"</code> - Sorted by totaltime in decreasing order.
* <code>"selftime"</code> - Sorted by selftime in decreasing order.
* <code>"childtime"</code> - Sorted by childtime in decreasing order.
* <code>"count"</code> or <code>"call count"</code> - Sorted by call count in decreasing order.

Format of the report:<br>
<pre>
<function name>
    Call count: The total amount that <function name> was called
    Total time: Time spend from the moment the function is enterd until the function returns. 
                In case the function is called multiple times then this is the sum of all their individual calls.
    Self time:  Time spend inside the function minus time spend inside child functions.
    Child time: Time spend in child functions.
    Average total time: Total time divided by Call count.
	Average child time:
	↳ Names of the biggest child time contributors

Profiler self time: Time spend inside functions of the profiler itself. The function times above have already been corrected for this so this is just for reference.
</pre>

Example:<br>
Print the report to the console:
<syntaxhighlight lang="lua">
mw.log(profiler:report())
</syntaxhighlight>

===Full example===
<syntaxhighlight lang="lua">
local debug = require("Module:Debug")
local profiler = debug.newProfiler()

local p = {}

function p.main(frame)
    local time = os.clock()
    while os.clock()-time < 0.1 do end  -- wait for 0.1 seconds

    profiler:timeStart("while loop")
    time = os.clock()
    while os.clock()-time < 0.2 do end
    profiler:timeStop("while loop")
end

function p.test()   -- function to set up the profiler, this function will then be called from the console
    profiler:setHooks{{table = p, tname = "p"}}
    local frame = debug.makeFrame{title = "some title", args = {}}
    p.main(frame)
    profiler:report()
end

return p
</syntaxhighlight>

Then type <code>p.test()</code> in the lua console and the following report is printed:
<pre>
p.main
    Call count:     1
    Total time:     0.300 000 
    Self time:      0.100 000  (33.3%)
    Child time:     0.200 000  (66.7%)
    Avg total time: 0.300 000 
    Avg self time:  0.100 000 
    ↳ while loop (66.7%)

while loop
    Call count:     1
    Total time:     0.200 000 
    Self time:      0.200 000  (100.0%)
    Child time:     0.000 000  (0.0%)
    Avg total time: 0.200 000 
    Avg self time:  0.200 000 

Total function call count: 2
Profiler self time: 0.000 000 
</pre>

===Timer resolution===
The profiler uses <code>os.clock()</code> internally to measure timing. The resolution of this clock is 10µs, 
so functions that take less than 10µs to complete will show as not having any execution time. 
For the same reason if a function is called a lot but has an average execution time of less than 50µs, error on the total time can quickly add up.