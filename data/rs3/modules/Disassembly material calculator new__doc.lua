{{Documentation}}

This module generates the calculators [[Calculator:Disassembly by material]] and [[Calculator:Disassembly by category]]. This uses Semantic MediaWiki data set by [[Template:Disassembly]].

This module should generally be invoked directly, as due to a quirk of MediaWiki parsing, the "post-expand include size" is double-counted when a module is invoked through a template. Several of the calculators are so large that they hit the size limit when used through a template, but do not when invoked directly. However, [[Template:Disassembly material calculator new]] is available for a 'cleaner' use on small calculators, if desired. Both have the same parameters.

Only one invocation of this module should be present on a page for material and category types, as they generate a javascript form using an ID.

==Usage==
<pre>
{{#invoke:Disassembly material calculator new|main|type=CALC TYPE|CALC PAGE}}
{{#invoke:Disassembly material calculator new|main|type=CALC TYPE|CALC PAGE|limit=YESNO|bucketlimit=NUM}}
</pre>
;Parameters
* <code>type</code> - Select the calculator type for the page. One of <code>material</code>, <code>special</code>, or <code>category</code>. Required.
* <code>1</code> (first and only unnamed parameter) - the calculator to generate. for <code>type=material</code>/<code>special</code>, this should be a material name; for <code>type=category</code>, this is a category name ([[:Category:Disassemble category]] subpagename). Required.
* <code>limit</code> - If present and yessy, will prefilter the calculator results by adding [[:Category:High buy limit]] to the Bucket query.
* <code>bucketlimit</code> - Set the limit for results returned by the Bucket query (a number). If not a number or not present, uses the maximum of 10,000.

<includeonly>[[Category:Calculator templates]]<includeonly>