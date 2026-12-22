{{Documentation}}
Uses [[Template:DPLlua helper]] to make it possible to include all parameters of a template while maintaining good performance. 

{{Helper module|name=DPLlua
|fname1 = ask(&nbsp;...&nbsp;)
|ftype1 = tables
|fuse1 = <code>ask</code> takes a series of tables each containing the settings for a DPL query; it will return the same number of result tables as input tables. All formatting settings are stripped from the config. If the config does not contain <code>include</code>, the result will be a simple list of page names. 
<pre>
{
	<pagename#1>,
	<pagename#2>,
	<pagename#3>,
}
</pre>
A query with an <code>include</code> of the form <code>include = '{template#1}:1:2:param1:param2, {template#2}:3:param1, %0'</code> will give a result like
<pre>
{
	['include'] = {
		['template#1'] = {
			[1] = val#1,
			[2] = val#2,
			['param1'] = val#3,
			['param2'] = val#4,
		},
		['template#2'] = {
			[3] = val#5,
			['param1'] = val#6,
		},
		['%0'] = val#7
	},
	['title'] = <pagename>
}
</pre>
You can also do <code>include = '{some template}'</code> which will include all parameters of that template in their unexpanded form (templates are not expanded but some content in parser tags is placed in strip markers).

If a template appears multiple times on the same page then that page will appear multiple times in the returned list where each appearance corresponds with an different occurrence of the template on that page. This behaviour can be changes by adding <code>groupMultiTemplateResults = true</code> to the dpl config which results in for example <code>val#1</code> of the above example will be be a table like <code>{val#1 of template 1, val#1 of template 2, ...}</code>, etc. 

If the config value <code>count</code> is larger than 500 it will automatically generate multiple DPL queries with offsets and their outputs will be combined in the returned result.

If the DPL throws an error it will be available in the <code>error</code> field of the output.

Differences with normal DPL:
* All formatting options are ignored
* Using <code>include = '{template}'</code> will include all the arguments of that template instead of expanding the template
* The parameter <code>count</code> can go higher than 500
* A new option <code>groupMultiTemplateResults</code> is added.
* When the value of a parameter is a table it will be expanded into multiple lines. E.g. doing <code>notcategory = {val#1, val#2}</code> will expand into 
<pre>
notcategory = val#1
notcategory = val#2
</pre>
Note, if you include a whole template (e.g. <code>include = '{some template}'</code>), content inside strip markers (not nowiki) can't be cleaned up inside lua so pipe characters (<code>&#124;</code>) will be replaced with <code><nowiki>§</nowiki></code> characters and the <code>{</code> and <code>}</code> characters are replaced by <code>&#10100;</code> (U+2774) and <code>&#10101;</code> (U+2775). Use <code>include = '{some template}, {some template}:1:2:3'</code> instead for the problem parameters.
|example =
<syntaxhighlight lang='lua'>
local dpl = require( 'Module:DPLlua' )

local a, b = dpl.ask( {
	    namespace = 'Module',
	    linksto = 'Module:Chart data',
	    distinct = 'strict',
	    ordermethod = 'title',
	    nottitlematch = '%/doc|%sandbox%|Exchange/%|Exchange historical/%|Chart data',
	    ignorecase = true
	},{
		namespace = '',
		ignorecase = 'true',
		uses = 'Template:Infobox Recipe',
		count = 1,
		include = '{Infobox Recipe}, {Infobox Item}'
	} )
mw.logObject( a )
mw.logObject( b )
--[=[
table#1 {
  "Module:Chart data/test chart",
  "Module:Chart data/xp chart",
  "Module:Drop rate calculator",
  "Module:Enum",
  "Module:LibraryUtil",
  "Module:Paramtest",
  "Module:Rgba",
  ["DPL time"] = 0.0206,
  ["Parse time"] = 0.0002,
}
table#1 {
  table#2 {
    ["include"] = table#3 {
      ["Infobox Item"] = table#4 {
        ["destroy"] = "Drop",
        ["disassembly"] = "N/A",
        ["equipable"] = "No",
        ["examine"] = "A decorated rune mace.",
        ["id"] = "46698",
        ["image"] = "[[File:Rune burial mace.png]]",
        ["kept"] = "reclaimable",
        ["members"] = "No",
        ["name"] = "Rune burial mace",
        ["quest"] = "No",
        ["release"] = "[[7 January]] [[2019]]",
        ["stackable"] = "No",
        ["tradeable"] = "No",
        ["update"] = "Mining and Smithing Rework",
        ["value"] = "1",
        ["weight"] = "0.04",
      },
      ["Infobox Recipe"] = table#5 {
        ["geValue"] = "no",
        ["level"] = "50",
        ["mat1"] = "Rune mace + 3",
        ["mat1price"] = "gemw",
        ["mat1qty"] = "1",
        ["members"] = "No",
        ["misc1"] = "You must use a [[burial Anvil]] or [[burial Forge|Forge]]",
        ["name"] = "Rune burial mace",
        ["skill"] = "smithing",
        ["skillXP"] = "960.0",
        ["ticks"] = "varies",
        ["ticksnote"] = "See [[Smithing#Forging_items|smithing page]] for details.",
      },
    },
    ["title"] = "Rune burial mace",
  },
  ["DPL time"] = 0.0206,
  ["Parse time"] = 0.00059,
}
]=]
</syntaxhighlight>
}}