{{Documentation}}
Allows translation of item, npc, music and quest names. Data is stored in subpages of this module, see [[#Data Modules|data modules]] below. Function <code>main</code> is invoked by the [[Calculator:Translations/template]].

==Helper Functions==
{{Helper module
|name = Translations

|fname1 = _main(inp, opts)
|ftype1 = string/number, table
|fuse1 = Generates a table of translations for the given input <code>inp</code>. Options are passed as a table of key-value pairs, available options are
* <code>dataType</code> the type of thing being translated, one of ''item'', ''npc'', ''quest'' or ''music''. Defaults to ''item''.
* <code>fuzzy</code> whether the input should be seen as imprecise ''true'' or exact ''false''. Defaults to false.
Returns a table containing the id and all available translations (en, pt, fr, de).
|fname2 = _simple(inp, lang, dtype, out)
|ftype2 = string, string, string, string
|fuse2 = Returns the requested translation for the given input as a plain string. This looks for exact values.
* <code>inp</code> the input to look for, based on <code>lang</code>
* <code>lang</code> the language of the input, one of ''id'',  ''en'', ''pt'', ''fr'', or ''de''.
* <code>dtype</code> the type of the inputm one of ''item'', ''npc'', ''quest'' or ''music''.
* <code>out</code> the desired output language, one of ''id'',  ''en'', ''pt'', ''fr'', or ''de''.
|example = <syntaxhighlight lang='lua'>
local trans = require( 'Module:Translations' )
mw.log( trans._main( 'Bond' ) ) --> <table class="wikitable sortable"><th>ID</th><th>English</th><th>Portuguese</th><th>French</th><th>German</th><tr><td>29492</td><td>Bond</td><td>Nota</td><td>N/A</td><td>N/A</td></tr></table>
mw.log( trans._simple( 'Bond', 'en', 'item', 'pt') ) --> Nota
</syntaxhighlight>
}}

==Data Modules==
{{Special:Prefixindex/Module:Translations/
|hideredirects=1
}}

<noinclude>[[pt:Módulo:Traduções/doc]]</noinclude>
<includeonly>[[pt:Módulo:Traduções]]</includeonly>