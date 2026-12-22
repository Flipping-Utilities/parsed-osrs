local p = {};

p.stat_override_names = {
	rs3 = {
		'overall',
		'attack',
		'defence',
		'strength',
		'constitution',
		'ranged',
		'prayer',
		'magic',
		'cooking',
		'woodcutting',
		'fletching',
		'fishing',
		'firemaking',
		'crafting',
		'smithing',
		'mining',
		'herblore',
		'agility',
		'thieving',
		'slayer',
		'farming',
		'runecrafting',
		'hunter',
		'construction',
		'summoning',
		'dungeoneering',
		'divination',
		'invention',
		'archaeology',
		'necromancy',
		'runescore',
	},
	osrs = {
		'overall',
		'attack',
		'defence',
		'strength',
		'constitution',
		'ranged',
		'prayer',
		'magic',
		'cooking',
		'woodcutting',
		'fletching',
		'fishing',
		'firemaking',
		'crafting',
		'smithing',
		'mining',
		'herblore',
		'agility',
		'thieving',
		'slayer',
		'farming',
		'runecrafting',
		'hunter',
		'construction',
	},
};

p.rs3_modes = {
	['rs3'] = true,
	['rs3-ironman'] = true,
	['rs3-hardcore'] = true,
};

p.elite_skills = {
	invention = true,
};

p.skills_max = {
	herblore = 120,
	farming = 120,
	slayer = 120,
	dungeoneering = 120,
	invention = 120,
	archaeology = 120,
	necromancy = 120,
	thieving = 120,
	attack = 120,
	strength = 120,
	ranged = 120,
	magic = 120,
};

p.skills_virtual_max = {
	invention = 150,
};

p.not_skills = {
	runescore = true,
	overall = true,
};

p.hiscore_links = {
	['rs3'] = 'm=hiscore/compare.ws',
	['rs3-ironman'] = 'm=hiscore_ironman/compare.ws',
	['rs3-hardcore'] = 'm=hiscore_hardcore_ironman/compare.ws',

	['osrs'] = 'm=hiscore_oldschool/compare.ws',
	['osrs-ironman'] = 'm=hiscore_oldschool_ironman/hiscorepersonal',
	['osrs-ultimate'] = 'm=hiscore_oldschool_ultimate/hiscorepersonal',
	
	-- not currently supported by #hs:
	['osrs-hardcore'] = 'm=hiscore_oldschool_hardcore_ironman/hiscorepersonal',
	['osrs-deadman'] = 'm=hiscore_oldschool_deadman/hiscorepersonal',
	['osrs-seasonal'] = 'm=hiscore_oldschool_seasonal/hiscorepersonal',
	['osrs-tournament'] = 'm=hiscore_oldschool_tournament/hiscorepersonal',
};

p.ranks_string = {
	['rs3'] = 'Ranks',
	['rs3-ironman'] = 'Ranks',
	['rs3-hardcore'] = 'Ranks',

	['osrs'] = 'Ranks',
	['osrs-ironman'] = 'Ranks',
	['osrs-ultimate'] = 'Ranks',
	
	-- not currently supported by #hs:
	['osrs-hardcore'] = 'Ranks',
	['osrs-deadman'] = 'Ranks and XP',
	['osrs-seasonal'] = 'Ranks and XP',
	['osrs-tournament'] = 'Ranks and XP',
};

p.game_string = {
	['rs3'] = 'RuneScape',
	['rs3-ironman'] = 'RS Ironman',
	['rs3-hardcore'] = 'RS Hardcore Ironman',

	['osrs'] = 'Old School RuneScape',
	['osrs-ironman'] = 'OSRS Ironman',
	['osrs-ultimate'] = 'OSRS Ultimate Ironman',
	
	-- not currently supported by #hs:
	['osrs-hardcore'] = 'OSRS Hardcore Ironman',
	['osrs-deadman'] = 'OSRS Deadman mode',
	['osrs-seasonal'] = 'OSRS League',
	['osrs-tournament'] = 'OSRS Tournament',
};

p.skill_cap_icons = {
	dragon = {
		virtual  = "Virtual level Dragon icon (120).png",
		["200m"] = "Virtual level Dragon icon (200m).png",
	},
	flame = {
		virtual  = "Virtual level Flame icon (120).png",
		["200m"] = "Virtual level Flame icon (200m).png",
	},
	gem = {
		virtual  = "Virtual level Gem icon (120).png",
		["200m"] = "Virtual level Gem icon (200m).png",
	},
	skull = {
		virtual  = "Virtual level Skull icon (120).png",
		["200m"] = "Virtual level Skull icon (200m).png",
	},
	sparkle = {
		virtual  = "Virtual level Sparkle icon (120).png",
		["200m"] = "Virtual level Sparkle icon (200m).png",
	},
	star = {
		virtual  = "Virtual level Star icon (120).png",
		["200m"] = "Virtual level Star icon (200m).png",
	},
	sword = {
		virtual  = "Virtual level Sword icon (120).png",
		["200m"] = "Virtual level Sword icon (200m).png",
	},
	triskelion = {
		virtual  = "Virtual level Triskelion icon (120).png",
		["200m"] = "Virtual level Triskelion icon (200m).png",
	},
};

return p;