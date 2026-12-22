{{documentation}}
This module provides easy processing of arguments passed to Scribunto from #invoke.
{{Helper module
|name = Arguments
|fname1 = getArgs
|ftype1 = table, table
|fuse1 = Get the argument tables. If we were passed a valid frame object, get the frame arguments (fargs) and the parent frame arguments (pargs), depending on the options set and on the parent frame's availability. If we weren't passed a valid frame object, we are being called from another Lua module or from the debug console, so assume that we were passed a table of args directly, and assign it to a new variable (luaArgs).
}}