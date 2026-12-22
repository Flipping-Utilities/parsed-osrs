{{Documentation}}
{{Helper module
|name=Edit button
|fname1=<nowiki>( [text|'edit'] )</nowiki>
|ftype1=string
|fuse1=Creates an edit button for the current page that the module is invoked on<br /><br /><code>text</code> defaults to "edit"
|example=
<syntaxhighlight lang='lua'>
local editBtn = require( 'Module:Edit button' )
mw.log( editBtn( 'Click to edit' ) ) --> [//runescape.wiki/w/Rune_dagger?action=edit Click to edit]

-- If used a lot without any text, it's better to do this
local editBtn = require( 'Module:Edit button' )() -- Only store the returned text
mw.log( editBtn ) --> [//runescape.wiki/w/Rune_dagger?action=edit edit]
</syntaxhighlight>
}}
<includeonly>[[pt:Módulo:Edit button]]</includeonly>
<noinclude>[[pt:Módulo:Edit button/doc]]</noinclude>