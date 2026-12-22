return {
	["title"] = "Kennel rewards",
	["sample"] = "rolls",
	["dropsLine"] = "DropsLineSearch",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total times kennel searched",
			["info"] = "The number of times the kennel has been searched",
			["required"] = true,
		},
		{
			["name"] = "coins500",
			["type"] = "number",
			["icon"] = "Coins 250.png",
			["label"] = "Coins",
			["info"] = "The number of coins you received",
			["required"] = true,
			["quantity"] = "500-750",
			["page"] = "Coins"
		},
		{
			["name"] = "bones",
			["type"] = "number",
			["icon"] = "Bones.png",
			["label"] = "Bones",
			["info"] = "The number of bones you received",
			["required"] = true,
			["quantity"] = "3-5",
			["page"] = "Bones"
		},
		{
			["name"] = "bigbones",
			["type"] = "number",
			["icon"] = "Big bones.png",
			["label"] = "Big bones",
			["info"] = "The number of big bones you received",
			["required"] = true,
			["quantity"] = "1-3",
			["page"] = "Big bones"
		},
		{
			["name"] = "grimyterromin",
			["type"] = "number",
			["icon"] = "Grimy tarromin.png",
			["label"] = "Grimy tarromin",
			["info"] = "The number of grimy tarromin you received",
			["required"] = true,
			["quantity"] = "1-3",
			["page"] = "Grimy tarromin"
		},
		{
			["name"] = "grimyguam",
			["type"] = "number",
			["icon"] = "Grimy guam.png",
			["label"] = "Grimy guam",
			["info"] = "The number of grimy guam you received",
			["required"] = true,
			["quantity"] = "1-3",
			["page"] = "Grimy guam"
		},
		{
			["name"] = "battlestaff",
			["type"] = "number",
			["icon"] = "Battlestaff.png",
			["label"] = "Battlestaff",
			["info"] = "The number of battlestaves you received",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Battlestaff"
		},
		{
			["name"] = "goldring",
			["type"] = "number",
			["icon"] = "Gold ring.png",
			["label"] = "Gold ring",
			["info"] = "The number of gold rings you received",
			["required"] = true,
			["quantity"] = "1-2",
			["page"] = "Gold ring"
		},
		{
			["name"] = "oaklogs",
			["type"] = "number",
			["icon"] = "Oak logs.png",
			["label"] = "Oak logs",
			["info"] = "The number of oak logs you received",
			["required"] = true,
			["quantity"] = "1-2",
			["page"] = "Oak logs"
		},
		{
			["name"] = "leatherboots",
			["type"] = "number",
			["icon"] = "Leather boots.png",
			["label"] = "Leather boots",
			["info"] = "The number of leather boots you received",
			["required"] = true,
			["quantity"] = "1-2",
			["page"] = "Leather boots"
		},
		{
			["name"] = "gnomeball",
			["type"] = "number",
			["icon"] = "Gnomeball.png",
			["label"] = "Gnomeball",
			["info"] = "The number of gnomeballs you received",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Gnomeball"
		},
		{
			["name"] = "silveryfeather",
			["type"] = "number",
			["icon"] = "Silvery feather.png",
			["label"] = "Silvery feather",
			["info"] = "The number of silvery feathers you received",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Silvery feather"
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