{{Documentation|isData=1}}
==Recipes==
The data of recipes is stored in this data module as a Lua script. The key of a recipe in a group table should be the alias of the potion, which is the name of the potion without dose suffix, for example <code>Buckthorn potion (unfinished)</code>, <code>Spirit attraction potion</code>. There is one exception of ''hidden'' <code>coconut</code> group which the keys are to index the recipe of selected method. 

When there is new Herblore recipe released, it should be added to appropriate group of the potions. Currently they are placed in a group by level, from low to high.

===Groups===
There are total 24 groups of recipes in the data as follows.
{| class="wikitable"
! Module attribute name
! UI name
|-
| <code>herb</code>
| Clean herbs
|-
| <code>unfinished</code>
| Unfinished potions
|-
| <code>standard</code>
| Standard potions
|-
| <code>combinations</code>
| Combination potions
|-
| <code>overload_variants</code>
| Overload variants
|-
| <code>primal</code>
| Primal extract
|-
| <code>primal_pulp</code>
| Primal fruit pulp
|-
| <code>adrenaline</code>
| Adrenaline crystal
|-
| <code>juju_herb</code>
| Clean juju herbs
|-
| <code>juju_unfinished</code>
| Unfinished juju potions
|-
| <code>juju</code>
| Juju potions
|-
| <code>barbarian</code>
| Barbarian mix
|-
| <code>bomb</code>
| Bomb
|-
| <code>powerburst</code>
| Powerbursts
|-
| <code>tar</code>
| Tar
|-
| <code>burner</code>
| Deployable herb burner
|-
| <code>daemonheim_herb</code>
| Daemonheim - clean herbs
|-
| <code>daemonheim_unfinished</code>
| ''Unused'' because it has no experience gained and merged into <code>daemonheim</code>
|-
| <code>daemonheim</code>
| Daemonheim - potions
|-
| <code>grinding</code>
| ''Hidden'', it is used to replace ground ingredients when selecting "Manual grinding"
|-
| <code>telekinetic_grind</code>
| ''Hidden'', it is used to replace ground ingredients when selecting "Telekinetic Grind"
|-
| <code>manual_filling</code>
| ''Hidden'', it is used to replace vials of water when selecting "Manual filling"
|-
| <code>humidify</code>
| ''Hidden'', it is used to replace vials of water when selecting "Humidify"
|-
| <code>coconut</code>
| ''Hidden'', it is used to replace coconut milk when selecting "Opened coconut" or "Whole coconut"
|}

===Recipe===
Here is the data structure of a recipe.
{| class="wikitable"
! Key name
! Key type
! Required
! Default
! Description
|-
| <code>name</code>
| String
| {{Yes}}
| <code>nil</code>
| Name of product.
|-
| <code>alias</code>
| String
| {{No}}
| <code>nil</code>
| Hidden attribute for categorisation, derived from the name of the potion.
|-
| <code>level</code>
| Number
| {{Yes}}
| <code>nil</code>
| Level required to complete.
|-
| <code>xp</code>
| Number
| {{Yes}}
| <code>nil</code>
| Experience gained. If it is a recipe of potion, it cannot be <code>0</code> experience. <code>0</code> experience is applicable for raw materials.
|-
| <code>price</code>
| String
| {{No}}
| <code>gemw</code>
| See [[#Price source]].
|-
| <code>method</code>
| String
| {{No}}
| <code>nil</code>
| The text displays under the name of the recipe, to distingish different recipes of single potion.
|-
| <code>multiplier</code>
| Number
| {{No}}
| <code>1</code>
| The number of product the recipe used to make.
|-
| <code>ingredient_set</code>
| Boolean
| {{No}}
| <code>false</code>
| Set to <code>true</code> if any ingredient set put in the material list.
|-
| <code>tick</code>
| Number
| {{No}}
| Depends on the category of the recipe.
| The tick required to make the product, ignore the tick for mixing single potion.
|-
| <code>soc_quicker</code>
| Boolean
| {{No}}
| <code>true</code>
| Set to <code>false</code> if it cannot benefit from faster making effect of scroll of cleansing but it can still benefit from Wasteless Herblore ability.
|-
| <code>cape120_required</code>
| Boolean
| {{No}}
| <code>false</code>
| Set to <code>true</code> if the recipe requires Herblore master cape perk.
|-
| <code>four_dose</code>
| String
| {{No}}
| <code>nil</code>
| The name of four dose version of the potion. Currently this attribute is only for extreme prayer potion.
|-
| <code>improved</code>
| Number
| {{No}}
| <code>nil</code>
| The star of the improved recipe.
* <code>0</code> equals to the original recipe (1 star)
* <code>1</code> equals to the improved +1 recipe (2 star)
* <code>2</code> equals to the improved +2 recipe (3 star) 
|-
| <code>rusty</code>
| Boolean
| {{No}}
| <code>false</code>
| Set to <code>true</code> if it is tradable from/to Smuggler.
|-
| <code>dose</code>
| Number
| {{No}}
| Derived from the name of the potion.
| The dose the recipe produces.
|-
| <code>flaskable</code>
| Boolean
| {{No}}
| <code>false</code>
| Set to <code>true</code> if it is able to decant to flask. It is automatically set to true according to another table.
|-
| <code>decantable</code>
| Boolean
| {{No}}
| <code>false</code>
| Set to <code>true</code> if it is able to decant to one, two, three and four doses of potion. It is automatically set to true according to another table. Currently only standard and juju potions are set to <code>true</code>.
|-
| <code>has_product</code>
| Boolean
| {{No}}
| <code>true</code>
| Set to <code>false</code> if it is not a recipe making products. Currently only training methods of using Deployable herb burner are set to <code>false</code>.
|-
| <code>mats</code>
| Table (number indexed)
| {{Yes}}
| <code>nil</code>
| See [[#Materials]].
|-
| <code>recipes</code>
| Table (number indexed)
| {{No}}
| <code>nil</code>
| Subset of a "Recipe". It is used to describe different recipes making the same potion, including different sets of ingredients, improved recipes, ingredient variation, Herblore master cape perk, ingredient set preset, etc.
|-
| <code>remaining_vial</code>
| Table
| {{No}}
| <code>nil</code>
| See [[#Remaining vials]].
|-
|}

===Materials===
Here is the data structure of materials.
{| class="wikitable"
! Key name
! Key type
! Required
! Default
! Description
|-
| <code>name</code>
| String
| {{Yes}}
| <code>nil</code>
| Name of material.
|-
| <code>qty</code>
| Number
| {{Yes}}
| <code>nil</code>
| Required quantity of material.
|-
| <code>price</code>
| String
| {{No}}
| <code>gemw</code>
| See [[#Price source]].
|-
| <code>soc</code>
| String
| {{No}}
| <code>nil</code>
| Applicability to scroll of cleansing. Set to <code>no</code> if material saving effect of scroll of cleansing is not applicable to the materials.
|-
|}

===Remaining vials===
Here is the data structure of remaining vials.
{| class="wikitable"
! Key name
! Key type
! Required
! Default
! Description
|-
| <code>category</code>
| String
| {{No}}
| <code>standard</code>
| Possible values:
* <code>standard</code> - Vial
* <code>juju</code> - Juju vial
* <code>combinations</code> - Crystal flask
* <code>bomb</code> - Bomb vial
* <code>powerburst</code> - Powerburst vial
* <code>daemonheim</code> - Vial (Dungeoneering)
|-
| <code>qty</code>
| Number
| {{No}}
| <code>0</code>
| Remaining quantity of vials
|-
|}

===Price source===
Here is the possible values of price source:
{| class="wikitable"
!Value
!Description
|-
|<code>gemw</code>
|Grand exchange guide price.
|-
|<code>calcvalue</code>
|Calculated value. Always used on the untradable materials.
|-
|<code>no</code>
|Not specified. Always used on the untradable products. Sometimes used on some untradable items.
|-
|<code>dung</code>/<code>dungeoneering</code>/<code>daemonheim</code>
|Price traded from/to Smuggler.
|-
|<code>mat</code>/<code>comp</code>
|Calculated value.
|-
|<code>highalch</code>
|High alchemy value.
|-
|<code>store</code>
|Store price.
|-
|Fixed amount
|Usually a regular price of the item exchanged from/to NPCs.
|-
|Wiki text expressing the customised price
|Usually a irregular price or floating price.
|}
<noinclude>
===Example===
<pre>
p.example = {
    ["Super energy"] = {
        name = "Super energy (3)",
        level = 52,
        xp = 117.5,
        mats = {
            {
                name = "Avantoe potion (unfinished)",
                qty = 1,
            },
            {
                name = "Mort myre fungus",
                qty = 1,
            },
        },
    },
    ["Sticky bomb"] = {
        name = "Sticky bomb",
        recipes = {
            {
                level = 101,
                xp = 1000,
                remaining_vial = { qty = 1, category = "standard" },
                mats = {
                    {
                        name = "Bomb vial",
                        qty = 1,
                    },
                    {
                        name = "Primal extract",
                        qty = 1,
                    },
                    {
                        name = "Beak snot",
                        qty = 2,
                    },
                    {
                        name = "Dinosaur claws",
                        qty = 2,
                    },
                    {
                        name = "Clean cadantine",
                        qty = 1,
                    },
                },
            },
            {
                improved = 2,
                level = 105,
                xp = 1000,
                tick = 2,
                remaining_vial = { qty = 1, category = "standard" },
                mats = {
                    {
                        name = "Bomb vial",
                        qty = 1,
                    },
                    {
                        name = "Primal extract",
                        qty = 1,
                    },
                    {
                        name = "Beak snot",
                        qty = 1,
                    },
                    {
                        name = "Dinosaur claws",
                        qty = 1,
                    },
                    {
                        name = "Clean cadantine",
                        qty = 1,
                    },
                },
            },
        },
    },
    ["Elder overload potion"] = {
        name = "Elder overload potion (6)",
        price = "no",
        recipes = {
            {
                level = 106,
                xp = 850,
                remaining_vial = { qty = 1, category = "standard" },
                mats = {
                    {
                        name = "Supreme overload potion (6)",
                        qty = 1,
                        price = "calcvalue",
                    },
                    {
                        name = "Primal extract",
                        qty = 1,
                    },
                    {
                        name = "Clean fellstalk",
                        qty = 1,
                    },
                },
            },
            {
                level = 106,
                xp = 3400,
                multiplier = 5,
                tick = 8,
                soc_quicker = false,
                cape120_required = true,
                method = "Batch of elder overload potion (6)'s",
                remaining_vial = { qty = 4, category = "standard" },
                mats = {
                    {
                        name = "Supreme overload potion (6)",
                        qty = 4,
                        price = "calcvalue",
                    },
                    {
                        name = "Primal extract",
                        qty = 4,
                    },
                    {
                        name = "Clean fellstalk",
                        qty = 4,
                    },
                },
            },
        }
    },
}
</pre></noinclude>