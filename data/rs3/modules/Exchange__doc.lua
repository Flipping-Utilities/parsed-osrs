{{Documentation|DependencyList=no|ModuleToc=No}}
{{DependencyList|Module:Exchange}}{{#Invoke:Module toc|main}}

Powers most exchange pages and exchange-related modules and templates. If you only need to load a few prices in a module, consider using [[Module:ExchangeLite]] instead; for large amount of prices use this module instead as it offers much better performance at the cost of a larger overhead.

{{Helper module|name=Exchange
|fname1=<nowiki>_price( item, [multi|1], [format|false], [round|nil], [default|nil])</nowiki>
|ftype1=string, number, boolean, boolean, number
|fuse1=Gets the current GE price of <code>item</code>, multiplied by <code>multi</code> (default 1), rounded to <code>round</code> decimal places (default unrounded), and if <code>format</code> is true, formatted with thousands separators (default false). If a default number value is given, that value will be used instead if the item cannot be found.
If <code>format</code> is true a string is returned, otherwise a number is returned.
|fname2=<nowiki>_priceViaModule( item, [multi|1], [format|true], [round|nil] )</nowiki>
|ftype2=string, number, boolean, boolean
|fuse2=Same as <code>_price()</code> but slower and a smaller overhead. Can be used if you only need a few prices but consider using [[Module:ExchangeLite]] instead.
|fname3=_value( item )
|ftype3=string
|fuse3=Returns the value of <code>item</code> as a number.
|fname4=_highalch( item )
|ftype4=string
|fuse4=Returns the high alch value of <code>item</code> as a number, accounting for alch multipliers.
|fname5=_lowalch( item )
|ftype5=string
|fuse5=Returns the low alch value of <code>item</code> as a number, accounting for alch multipliers.
|fname6=_alchable( item )
|ftype6=string
|fuse6=Returns the alchablility of <code>item</code> as a boolean.
|fname7=_alchmultiplier( item )
|ftype7=string
|fuse7=Returns the alchemy multiplier of <code>item</code> (default 0.6) as a number.
|fname8=_limit( item )
|ftype8=string
|fuse8=Returns the GE limit of <code>item</code> as a number.
|fname9=<nowiki>_diff( item, [format|false] )</nowiki>
|ftype9=string, boolean
|fuse9=Returns the difference of the current GE price and the previous GE price for <code>item</code> as a number. If <code>format</code> is true, return a string of the difference formatted with thousands separators.
|fname10=_exists( item )
|ftype10=string
|fuse10=Checks if the module for <code>item</code> exists, returns a boolean.
|example=
<syntaxhighlight lang='lua'>
local exchange = require( 'module:Exchange' )
mw.log( exchange._price( 'Rune dagger' ) ) --> 9684
mw.log( exchange._price( 'Rune dagger', 1.055, true ) ) --> '10,216.62'
mw.log( exchange._price( 'Rune dagger', 1.055, true, 0 ) ) --> '10,217'
mw.log( exchange._price( 'Rune dagger', 1.055, true, -3 ) ) --> '10,000'
mw.log( exchange._priceViaModule( 'Rune dagger' ) ) --> 9684
mw.log( exchange._value( 'Rune dagger' ) ) --> 1668
mw.log( exchange._highalch( 'Rune dagger' ) ) --> 1000
mw.log( exchange._lowalch( 'Rune dagger' ) ) --> 667
mw.log( exchange._alchable( 'Rune dagger' ) ) --> true
mw.log( exchange._alchmultiplier( 'Rune dagger' ) ) --> 0.6
mw.log( exchange._limit( 'Rune dagger' ) ) --> 100
mw.log( exchange._diff( 'Rune dagger' ) ) --> 0
mw.log( exchange._exists( 'Rune dagger' ) ) --> true
</syntaxhighlight>
}}

{{External|os}}