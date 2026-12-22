{{Documentation}}
{{Helper module
|name = Break Isolation
|fname1 = prevent_caching()
|ftype1 = ()
|fuse1 = If you are doing anything impure with this module, call this function so fragments like template substitutions or module invocations are not cached by the parser.
|fname2 = get_module_store(name)
|ftype2 = (string)
|fuse2 = Given a name of a module, return an object. The object that is returned will be the same object when the same name is given, even across different <syntaxhighlight lang="wikitext" inline>{{#invoke}}</syntaxhighlight>s
|fname3 = cache_functions
|ftype3 = (string)
|fuse3 = Given the name of a module, returns a "cache" decorator that, given a name and a function, will return a function that will memoise the results of that function. This cache will persist across different invocations.

Only use this with pure functions where the arguments are strings, integers, nil or boolean only. Supports any number of arguments, but note that `f(1)` and `f(1, nil)` will have different cache values (extra arguments are *not* ignored)

Supports any results, but note that if the result is cached, it will be calling the function from the first invocation context where it is cached. Will return a clone of the cached result every time to prevent modification (so do not rely on metatables or other tables having the same identity)
}}

This can be used similarly to [[mw:Special:MyLanguage/Extension:VariablesLua|<code>mw.ext.VariablesLua.vardefine</code>/<code>var</code>]] but allows any Lua object or function (not just strings).

Since this is essentially a global object, all caveats and warnings about global variables apply.