return {
	["title"] = "Phosphosseous",
	["sample"] = "received",
	["dropsLine"] = "DropsLineReward",
	["fields"] = {
		{
			["name"] = "total",
			["type"] = "number",
			["icon"] = nil,
			["label"] = "Total received",
			["placeholder"] = "# received",
			["info"] = "The number of Phosphosseous loot you have received",
			["required"] = true
		},
		{
			["name"] = "basicPhosphosseousSpoils",
			["type"] = "number",
			["icon"] = "Basic Phosphosseous spoils.png",
			["label"] = "Basic Phosphosseous spoils",
			["info"] = "The number of basic Phosphosseous spoils you received",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Basic Phosphosseous spoils",
			["overrideRarity"] = "9498/10000",
			
		},
		{
			["name"] = "impressivePhosphosseousSpoils",
			["type"] = "number",
			["icon"] = "Impressive Phosphosseous spoils.png",
			["label"] = "Impressive Phosphosseous spoils",
			["info"] = "The number of impressive Phosphosseous spoils you received",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Impressive Phosphosseous spoils",
			["overrideRarity"] = "500/10000",
		},
		{
			["name"] = "prestigiousPhosphosseousSpoils",
			["type"] = "number",
			["icon"] = "Prestigious Phosphosseous spoils.png",
			["label"] = "Prestigious Phosphosseous spoils",
			["info"] = "The number of prestigious Phosphosseous spoils you received",
			["required"] = true,
			["quantity"] = 1,
			["page"] = "Prestigious Phosphosseous spoils",
			["overrideRarity"] = "2/10000",
		},
		{
			["name"] = "evidence",
			["type"] = "text",
			["icon"] = nil,
			["label"] = "Evidence",
			["placeholder"] = "Optional",
			["info"] = "Any notes or a link to an image",
			["required"] = false,
		},
	}
}