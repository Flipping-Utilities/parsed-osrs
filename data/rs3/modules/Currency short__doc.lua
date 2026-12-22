{{documentation}}
{{Helper module
|name = Currency short
|fname1 = <nowiki>_amount( amount, coinType, [precise|false] )</nowiki>
|ftype1 = number/string, string, boolean
|fuse1 = Returns a string with the correct currency image followed by a formatted and colour coded <code>amount</code>. 
* <code>amount</code> - number to format.
* <code>coinType</code> - type of image to use.
* <code>precise</code> - don't shorten <code>amount</code> to <code>k</code> or <code>M</code> if <code>precise = true</code>. Default is <code>false</code>.
Current supported coin types are <code>chimes</code>, <code>coins</code>, <code>rusty</code>, and <code>zemomarks</code>.
|example =
<syntaxhighlight lang='lua'>
local currency = require( 'Module:Currency short' )._amount
mw.log( currency( 10000, 'coins' ) ) --> '<span class="coins coins-10000 coins-pos">10,000</span>'
mw.log( currency( 100000, 'rusty' ) ) --> '<span class="coins rusty-coins-10000 coins-pos">100<b>k</b></span>'
mw.log( currency( -100000, 'rusty', true ) ) --> '<span class="coins rusty-coins-10000 coins-neg">-100,000</span>'
</syntaxhighlight>
}}