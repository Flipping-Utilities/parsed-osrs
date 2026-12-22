{{documentation}}
==What a schema looks like==
<pre>
["charms"] = {
	["title"] = "Charm",
	["sample"] = "kills",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total kills",
			["placeholder"] = "# kills",
			["info"] = "The amount of monsters you have killed",
			["required"] = true
		},
		{
			["name"] = "gold",
			["type"] = "number",
			["icon"] = "Gold charm.png",
			["label"] = "Gold",
			["placeholder"] = "# gold charms",
			["info"] = "The amount of gold charms you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Gold charm"
		},
		...Additional fields...
		{
			["name"] = "evidence",
			["type"] = "text",
			["icon"] = nil,
			["label"] = "Evidence",
			["placeholder"] = "Optional",
			["info"] = "Any notes or a link to an image",
			["required"] = false
		}
	}
},
</pre>

==How to update this page==
===Syntax===
# The first parameter is the schema name. This should be in lowerCamelCase format and for items such as bird's nests with multiple forms should have the item type first. i.e. birdsNestEgg and birdsNestRing.
# The <code>title</code> parameter is for the title on the form. i.e. A value of <code>Charm</code> will give <code>Charm data</code> on the form.
# The <code>sample</code> parameter is for the sample size text at the bottom of an aggregated table. i.e. A value of <code>kills</code> will give <code>Based on a sample of 1,330 kills.</code>
# The <code>fields</code> paramter contains the definitions for each field on the form. Each schema must contain both total and evidence fields as well as fields for each item.
## The <code>name</code> parameter is the identifier for the field. This should be in lowerCamelCase format.
## The <code>type</code> parameter is the form field type. Only <code>number</code> and <code>text</code> is supported.
## The <code>icon</code> parameter is for the image file that is displayed on the form and on the aggregated tables. This should '''not''' include the <code>File:</code> prefix.
## The <code>label</code> parameter is for the label that is displayed for each field.
## The <code>placeholder</code> parameter is for the placeholder in each input field.
## The <code>info</code> parameter is for the info helper that is displayed on the form.
## The <code>required</code> parameter is for a boolean value that defines if the field is required to be completed.
## The <code>quantity</code> parameter is for the number of that item received at once.
## The <code>page</code> parameter is for the page that the image links to in the aggregated tables.

===Troubleshooting===
What is a script error? A script error means something went wrong. If you understand Lua, you can take a chance yourself, or you can post a message to [[Module talk:DataSchema]] or [[RS:A]]/[[RS:UH]].

By default, you will be prevented from saving a change to these pages if your edit has a syntax error. You may need to start from scratch and follow the instructions more obediently. If you think you did as described perfectly and still can't save, then post a message to [[Module talk:DataSchema]] or [[RS:A]]/[[RS:UH]].

If something isn't displaying correctly, that's not good. Post a message to [[Module talk:DataSchema]] or [[RS:A]]/[[RS:UH]].

==Existing schemas==
{| class="wikitable sortable"
|-
! Schema !! Page
|-
| birdsNest || [[Bird's nest]]
|-
| birdsNestEgg || [[Bird's nest (raven egg)]], [[Bird's nest (blue egg)]], [[Bird's nest (green egg)]], [[Bird's nest (red egg)]]
|-
| birdsNestRing || [[Bird's nest (ring)]]
|-
| birdsNestSeedHigher || [[Bird's nest (cheap seeds)]]
|-
| birdsNestSeedLower || [[Bird's nest (seeds)]]
|-
| casketMahogany || [[Mahogany casket]]
|-
| casketOak || [[Oak casket]]
|-
| casketTeak || [[Teak casket]]
|-
| charms || All monsters that drop charms
|-
| chestDorgeshKaanAverage || [[Dorgesh-Kaan Average Chest]]
|-
| chestDorgeshKaanAverageOldak || [[Dorgesh-Kaan Average Chest]]
|-
| chestDorgeshKaanAverageZanik || [[Dorgesh-Kaan Average Chest]]
|-
| chestDorgeshKaanRich || [[Dorgesh-Kaan Rich Chest]]
|-
| chestGuTanoth || [[Chest (Gu'Tanoth)]]
|-
| chestMagicAxeHut || [[Chest (Magic axe hut)]]
|-
| geodeCrystal || [[Crystal geode]]
|-
| geodeIgneous || [[Igneous geode]]
|-
| geodeMetamorphic || [[Metamorphic geode]]
|-
| jadinkoAquatic || [[Aquatic jadinko]]
|-
| jadinkoAmphibious || [[Amphibious jadinko]]
|-
| jadinkoCamouflaged || [[Camouflaged jadinko]]
|-
| jadinkoCannibal || [[Cannibal jadinko]]
|-
| jadinkoCarrion || [[Carrion jadinko]]
|-
| jadinkoCommon || [[Common jadinko]]
|-
| jadinkoDiseased || [[Diseased jadinko]]
|-
| jadinkoDraconic || [[Draconic jadinko]]
|-
| jadinkoGuthix || [[Guthix jadinko]]
|-
| jadinkoIgneous || [[Igneous jadinko]]
|-
| jadinkoSaradomin || [[Saradomin jadinko]]
|-
| jadinkoShadow || [[Shadow jadinko]]
|-
| jadinkoZamorak || [[Zamorak jadinko]]
|-
| oysterAquarium || [[Oyster (aquarium)]]
|-
| prawnBall || [[Prawn balls|Prawn ball]]
|}