{{Documentation}}
Generates {{T|Infobox Seed}}

Use [[Module:Infobox Seed/sandbox]] for testing.

{| class="wikitable"
! Arg name
! Arg type
! Description
|-
| <code>name</code> / <code>seed</code>
| String
| The seed of the plant in question, for example the Tomato seed page's name would be 'Tomato seed'
|-
| <code>seedling</code>
| String
| The seedling of the plant in question if applicable
|-
| <code>seedlingW</code>
| String
| The seedling (w) of the plant in question if applicable
|-
| <code>sapling</code>
| String
| The sapling of the plant in question if applicable
|-
| <code>growing</code>
| String
| The name of growing plant if it is not the same as grown
|-
| <code>grown</code>
| String
| The name of fully grown plant
|-
| <code>plantXP</code>
| number
| The exact xp you get when planting the plant in question
|-
| <code>checkXP</code>
| number
| The exact xp you get when checking the plants final stage if applicable
|-
| <code>harvestXP</code>
| number
| The exact xp you get when harvesting produce from the plant
|-
| <code>harvestAction</code>
| number
| The max harvest action to fully harvest a plant, without any boost. Leave it blank if it is not a fixed amount.
|-
| <code>yieldPerHarvest</code>
| number
| The amount of yield per harvest without any boost. Fill in <code>Varies</code> if it is not a fixed amount.
|-
| <code>level</code>
| number
| The level required to plant the plant
|-
| <code>patch</code>
| String
| The location in which you plant the plant. Any available option in the following list, or page name of the patch if it is not found in the list. Use comma <code>,</code> to separate multiple farming patches if there are more than one patch.
* <code>allotment</code> - [[Allotment patch]]
* <code>flower</code> - [[Flower patch]]
* <code>herb</code> - [[Herb patch]]
* <code>hops</code> - [[Hops patch]]
* <code>bush</code> - [[Bush patch]]
* <code>tree</code> - [[Tree patch]]
* <code>fruit tree</code> - [[Fruit tree patch]]
* <code>calquat</code> - [[Calquat patch]]
* <code>spirit tree</code> - [[Spirit Tree Patch]]
* <code>elder tree</code> - [[Elder tree patch]]
* <code>crystal tree</code> - [[Crystal tree patch]]
* <code>money tree</code> - [[Money tree patch]]
* <code>cactus</code> - [[Cactus patch]]
* <code>mushroom</code> - [[Mushroom patch]]
* <code>evil turnip</code> - [[Evil turnip patch]]
* <code>jade vine</code> - [[Jade vine patch]]
* <code>nightshade</code> - [[Nightshade patch]]
* <code>harmony pillar</code> - [[Harmony pillar]]
* <code>vine flower</code> - [[Vine flower patch]]
* <code>vine herb</code> - [[Vine herb patch]]
* <code>vine bush</code> - [[Vine bush patch]]
* <code>fertile soil</code> - [[Fertile soil (Farming)]]
* <code>dungeoneering</code> - [[Farming patch (Dungeoneering)]]
* <code>arc</code> - [[Berry planter]]
* <code>wilderness herb</code> - [[Herb patch (Wilderness)]]
* <code>wilderness flower</code> - [[Flower patch (Wilderness)]]
* <code>potato</code> - [[Potato patch]]
|-
| <code>seedAmount</code>
| number
| The amount of seeds that are consumed when the plant is planted
|-
| <code>protection#type</code>
| <code>payment</code>, <code>item</code>, <code>relic</code>, <code>flower</code> or <code>location</code>
| The protection type needed to protect a plant
* <code>payment</code> - Payment to a farmer to protect a plant. The amount and the name of the payment needs to specify in <code>protection#amount</code> and <code>protection#name</code> field.
* <code>item</code> - An item to protect a plant. It is usually an item rewarded from [[Area Tasks achievements]]. The name needs to specify in <code>protection#name</code>, for example "Desert amulet 3".
* <code>relic</code> - An [[relic]] power to protect a plant. Currently "Pharm Ecology" is an only option to use this type.
* <code>flower</code> - Flowers plant on neighbouring flower patch to protect a plant. The page name needs to specify in <code>protection#name</code>, for example "Rosemary (Farming)".
* <code>location</code> - A location to protect a plant. Currently "Herb patch (Troll Stronghold)" is an only option to use this type.
|-
| <code>protection#name</code>
| String
| The protection item needed to protect a plant
|-
| <code>protection#amount</code>
| number
| The default number of protection payment needed to protect a plant, if it is payment to a farmer. Any reduction of [[Master farmer outfit]] will be automatically calculated and mentioned in the caption.
|-
| <code>cycle</code>
| number
| The number of cycles a plant takes to fully grow
|-
| <code>cycleLength</code>
| number (like <code>10</code>, in minutes) 
| The total time of a single cycle
|-
| <code>crop#name</code>
| String
| The name of the produce of a plant. If it is experience reward, put <code>Experience</code> in this field and put correspond skill to <code>crop#skill</code> field. If there is no crop, put <code>None</code> in this field.
|-
| <code>crop#skill</code>
| String
| The name of the skill of the "rewards" when harvest a plant, such as <code>Agility</code> experience from "Barberry bush"
|-
| <code>rootName</code>
| String
| The name of the root item of a tree stump.
|-
|}

==Example==
<pre>
{{Infobox Seed
|level = 75
|seed = Magic seed
|seedling = Magic seedling
|seedlingW = Magic seedling (w)
|sapling = Magic sapling
|grown = Magic tree (Farming)
|patch = tree
|plantXP = 145.5
|checkXP = 13768.3
|harvestXP = nil
|harvestAction = 1
|cropPerHarvest = 6
|seedAmount = 1
|protectionChoice = any
|protection1type = payment
|protection1name = Coconut
|protection1amount = 25
|protection1price = store
|cycle = 12
|cycleLength = 40
|growthPotion = Supreme growth potion (bushy)
|rapidGrowth = true
|regrow = true
|crop1name = Lergberries
|crop2name = Grapes of Saradomin
|crop3name = Grimy arbuck
|rootName = Magic roots
}}
</pre>