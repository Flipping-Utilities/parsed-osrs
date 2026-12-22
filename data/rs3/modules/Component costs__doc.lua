{{Documentation}}
Generates aprox prices for [[Materials|invention materials]] based on GE item prices that disassemble. Items and aggregation method per material are defined in [[Module:Component costs/data]]. The item disassembly data is defined in Bucket records of each item and should match that found in the {{t|Disassembly}} template on the items page. See [[RuneScape:Material prices]] for more information.

{{Helper module
|name = Component costs
|fname1 = _main(comp)
|ftype1 = string
|fuse1 = Returns the price (and reasoning) for an [[Materials|invention material]] as an object in the format:
<syntaxhighlight lang='lua'>
{
	['price'] = int,
    ['note'] = string
}
</syntaxhighlight>
The material name can either be the short or full form and capitalisation doesn't matter.
|fname2 = _price(comp)
|ftype2 = string
|fuse2 = Returns the price for an [[Materials|invention material]] as a number. The material name can either be the short or full form and capitalisation doesn't matter.
|example = <syntaxhighlight lang='lua'>
local compcost = require( 'Module:Component costs' )

local a = compcost._main( 'Refined components' )
mw.logObject( a )
--[=[
table#1 {
  ["note"] = "Based on the price of [[Junk refiner]] (assumes production of 20 components)",
  ["price"] = 1123.7,
}
--]=]

mw.log( compcost._price( 'Protective components' ) --> 33030.3
mw.log( compcost._price( 'protective' ) --> 33030.3
</syntaxhighlight>
}}