return {
	["title"] = "Sedimentary geode",
	["sample"] = "opened",
	["dropsLine"] = "DropsLineRW",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total opened",
			["placeholder"] = "# opened",
			["info"] = "The amount of geodes you have opened",
			["required"] = true
		},
		{
			["name"] = "spiritShard",
			["type"] = "number",
			["icon"] = "Spirit shards.png",
			["label"] = "Spirit shards",
			["placeholder"] = "# spirit shards",
			["info"] = "The amount of spirit shards you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Spirit shards",
			["overrideRarity"] = "100/200"
		},
		{
			["name"] = "opal",
			["type"] = "number",
			["icon"] = "Uncut opal.png",
			["label"] = "Opal",
			["placeholder"] = "# uncut opal",
			["info"] = "The amount of uncut opals you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Uncut opal",
			["overrideRarity"] = "40/200"
		},
		{
			["name"] = "jade",
			["type"] = "number",
			["icon"] = "Uncut jade.png",
			["label"] = "Jade",
			["placeholder"] = "# uncut jade",
			["info"] = "The amount of uncut jade you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Uncut jade",
			["overrideRarity"] = "25/200"
		},
		{
			["name"] = "redTopaz",
			["type"] = "number",
			["icon"] = "Uncut red topaz.png",
			["label"] = "Red topaz",
			["placeholder"] = "# uncut red topaz",
			["info"] = "The amount of uncut red topaz you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Uncut red topaz",
			["overrideRarity"] = "15/200"
		},
		{
			["name"] = "sapphire",
			["type"] = "number",
			["icon"] = "Uncut sapphire.png",
			["label"] = "Sapphire",
			["placeholder"] = "# uncut sapphires",
			["info"] = "The amount of uncut sapphires you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Uncut sapphire",
			["overrideRarity"] = "10/200"
		},
		{
			["name"] = "emerald",
			["type"] = "number",
			["icon"] = "Uncut emerald.png",
			["label"] = "Emerald",
			["placeholder"] = "# uncut emeralds",
			["info"] = "The amount of uncut emeralds you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Uncut emerald",
			["overrideRarity"] = "5/200"
		},
		{
			["name"] = "ruby",
			["type"] = "number",
			["icon"] = "Uncut ruby.png",
			["label"] = "Ruby",
			["placeholder"] = "# uncut rubies",
			["info"] = "The amount of uncut rubies you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Uncut ruby",
			["overrideRarity"] = "3/200"
		},
		{
			["name"] = "diamond",
			["type"] = "number",
			["icon"] = "Uncut diamond.png",
			["label"] = "Diamond",
			["placeholder"] = "# uncut diamonds",
			["info"] = "The amount of uncut diamonds you earned",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Uncut diamond",
			["overrideRarity"] = "2/200"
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