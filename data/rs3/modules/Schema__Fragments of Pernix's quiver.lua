return {
	["title"] = "Fragments of Pernix's quiver",
	["sample"] = "opened",
	["dropsLine"] = "DropsLineRW",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Tier 3 Troves opened",
			["placeholder"] = "# opened",
			["info"] = "The number of times you have opened a tier 3 elder trove with a tier 6 Pontifex shadow ring",
			["required"] = true
		},
		{
			["name"] = "fragments",
			["type"] = "number",
			["icon"] = "Fragments of Pernix's quiver.png",
			["label"] = "Fragments of Pernix's quiver",
			["placeholder"] = "# fragments",
			["info"] = "The amount of fragments of Pernix's quiver obtained",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Fragments of Pernix's quiver",
			["rarityNotes"] = "{{Refn|group=d|name=Pontifex shadow ring|Requires Pontifex shadow ring upgraded to tier 6.}}"
		},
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
}