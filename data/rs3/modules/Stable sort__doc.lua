{{documentation}}
'''Module:Stable sort''' implements a [https://en.wikipedia.org/wiki/Sorting_algorithm#Stability stable sorting] version of <code>table.sort</code> (which is not stable). This retains the relative position of elements if the comparison is that they are the same. You should generally use this with a custom function - there generally won't be any difference in a flat array, and <code>table.sort</code> is faster. This should be used with an array of tables where you are sorting on one of the elements/fields of the table.

{{Helper module|name=Stable sort
|fname1=(list)
|ftype1=Array
|fuse1=Stable sorts the list in-place, using <code>&lt;</code> as the comparison.
|fname2=(list, comp)
|ftype2=Array, function(a,b)
|fuse2=Stable sorts the list in-place, using the provided function as the comparison. The function has two parameters, a and b, and should return true when a is less than b (should come after b in the list).
}}