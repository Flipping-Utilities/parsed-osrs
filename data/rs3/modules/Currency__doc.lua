{{documentation}}
Formats many types of currency. Modules should ideally use [[Module:Currency short]] over this.

{{Helper module
|name=Currency
|fname1=_amount( amount, type )
|ftype1=number/string, string
|fuse1=Returns a string with <code>amount</code> colour coded and formatted with commas and an image of type <code>type</code> in front of it.
Current supported coin types are <code>chimes</code>, <code>coins</code>, <code>nocoins</code>, <code>nocoinsc</code>, <code>rusty</code>, and <code>zemomarks</code>.
<code>nocoins</code> has no image in front and <code>nocoinsc</code> adds the text 'coins' after the number.
|fname2=_coins( amount )
|ftype2=number/string
|fuse2=Returns a string with <code>amount</code> colour coded and formatted with commas and an image coins in front of it.
|example=
<syntaxhighlight lang='lua'>
local currency = require( 'Module:Currency' )._amount
mw.log( currency( 10000, 'coins' ) ) --> '<span class="coins inventory-image coins-10000 coins-pos">10,000</span>'
mw.log( currency( -10000, 'nocoins' ) ) --> '<span class="nocoins coins-neg">-10,000</span>'
mw.log( currency( 0, 'nocoinsc' ) ) --> '<span class="nocoins coins-zero">0 coins</span>'

local coins = require( 'Module:Currency' )._coins
mw.log( coins( 10000) ) --> '<span class="coins inventory-image coins-10000 coins-pos">10,000</span>'
</syntaxhighlight>
}}
<noinclude>[[pt:Módulo:Moedas/doc]]</noinclude>
<includeonly>[[pt:Módulo:Moedas]]</includeonly>