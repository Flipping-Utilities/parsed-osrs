{{Documentation}}
{{Helper module|name = Iterator

|fname1 = opairs(&nbsp;t&nbsp;)
|ftype1 = table
|fuse1 = Does the same as <code>pairs()</code> but makes sure it iterates in alphabetical order; numbers come before letters.

|fname2 = spairs(&nbsp;t&nbsp;)   
|ftype2 = table
|fuse2 = Inverse of <code>ipairs()</code>; only iterates over keys that are of the type string.

|fname3 = ospairs(&nbsp;t&nbsp;)
|ftype3 = table
|fuse3 = Same as <code>spairs()</code> but iterates in alphabetical order.

|fname4 = sortedPairs(&nbsp;t, func&nbsp;)
|ftype4 = table, function
|fuse4 = Iterates over all elements of <samp>t</samp> in the order defined by the sort function. The iterator returns three values, the current itertation index (like ipairs), the original key of the item and the value of the item.

|example =
<syntaxhighlight lang="lua">
local it = require( "Module:Iterator" )

local t = {
    a = 'string 1',
    d = 'string 2',
    b = 'string 3',
    4,
    6,
    5
}

for key, value in it.opairs( t ) do
    mw.log( 'key: ' .. key .. '; value: ' .. value )
end
-- key: 1; value: 4
-- key: 2; value: 6
-- key: 3; value: 5
-- key: a; value: string 1
-- key: b; value: string 3
-- key: d; value: string 2


local t2 = {
    a = 5,
    b = 4,
    c = 20,
    d = 1
}

for i, key, value in it.sortedPairs( t2, function(lhs, rhs) return lhs < rhs end ) do
    mw.log( 'i: ' .. i .. '; key: ' .. key .. '; value: ' .. value )
end
-- i: 1; key: d; value: 1
-- i: 2; key: b; value: 4
-- i: 3; key: a; value: 5
-- i: 4; key: c; value: 20
</syntaxhighlight>
}}