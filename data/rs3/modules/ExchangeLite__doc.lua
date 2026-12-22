{{documentation}}
This module is a simpler version of [[Module:Exchange]], designed to be used by most modules that only need to load a few GE prices. Loads data from Module:Exchange/Item name.

{{Helper module
|name=ExchangeLite
|fname1=load{ item&nbsp;=&nbsp;string, dataType&nbsp;=&nbsp;string }
|ftype1=table
|fuse1=Lightweight version of [[Module:Exchange]].

Returns the data type requested for the specified item. Any of the fields of an exchange page can be used (see [[Module:Exchange/Fire rune]])
|fname2=price( item )
|ftype2=string
|fuse2=Returns the Grand exchage price of <code>item</code> as a number.
|fname3=volume( item )
|ftype3=string
|fuse3=Returns the Grand exchange sale volume of <code>item</code> as a number.
|example=
<syntaxhighlight lang='lua'>
local exchange = require( 'Module:ExchangeLite' )
mw.log( exchange.load{ item = 'Rune dagger', dataType = 'limit' } ) --> 100
mw.log( exchange.price( 'Rune dagger' ) ) --> 9684
mw.log( exchange.volume( 'Rune dagger' ) ) --> 1
</syntaxhighlight>
}}
<noinclude>[[pt:Módulo:MercadoLite/doc]]</noinclude>
<includeonly>[[pt:Modulo:MercadoLite]]</includeonly>