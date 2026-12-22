{{Documentation}}
A common library used for calculator or establishing information for herbs and/or farming of said herbs.

This module can only be invoked from other Lua modules and cannot be used by itself.

{| class="wikitable"
! Function
! Parameter
! Return type
! Description
|-
| <code>getHerbInfo</code>
| String. Name of the herb (without seed, grimy, clean)
| Table
| HerbInfo
* <code>herbName</code> string, name of the herb
* <code>lv1Const</code> integer, level 1 harvest life variable
* <code>lv99Const</code> integer, level 99 harvest life variable
* <code>herbPrice</code> decimal, price of the clean herb
* <code>grimyPrice</code> decimal, price of the grimy herb
* <code>seedPrice</code> decimal, price of the herb seed
* <code>requiredLevel</code> integer, level required to plant the herb seed
|-
| <code>getAuraInfo</code>
| String. Name, or partial name of the aura.
| Decimal
| Decimal value representing the extra harvest chance of the provided aura.
|-
| <code>getPlantPowerInfo</code>
| String. Name, or partial name of the plant power.
| Table
| PlantPowerInfo
* <code>seeds</code> integer, amount of seeds used
* <code>lives</code> integer, amount of total lives
|-
| <code>getCompostInfo</code>
| String. Name, or partial name of the compost.
| Table
| CompostInfo
* <code>name</code> string, name of the compost item
* <code>preventDiseaseFactor</code> integer
* <code>extraHarvestLife</code> integer, extra harvest lives
* <code>leprechaunFee</code> integer, price for auto-compost
* <code>price</code> integer, G.E. price of the compost item
|-
|}