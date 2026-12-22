{{documentation}}
{{Helper module
|name = Currency Image
|fname1 = ( name, quantity )
|ftype1 = string, number/string
|fuse1 = Returns the correct currency image name for the number.
* <code>name</code> is the case insensitive currency name.
* <code>quantity</code> is a number, or comma-separated string of numbers, the maximum of which will be used.
Supported currency names are: {{#invoke:Currencies|doc|list}}
|example=
<syntaxhighlight lang='lua'>
local currencyImage = require( 'Module:Currency Image' )
mw.log( currencyImage( 'Coins', 300 ) ) --> 'Coins_250.png'
mw.log( currencyImage( 'Runecoins', -300 ) ) --> 'Runecoin.png'
mw.log( currencyImage( 'Zemomark', '10, 300, 1000' ) ) --> 'Zemomark_1000.png'
</syntaxhighlight>
}}
<includeonly>[[pt:Módulo:Currency Image]]</includeonly>
<noinclude>[[pt:Módulo:Currency Image/doc]]</noinclude>