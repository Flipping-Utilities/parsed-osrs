local p = {}

p.challenges = {
	-- Bronze challenges
	{
		{
			name = "Novice World Traveller",
			description = "Clear any 5 worlds."
		},
		{
			name = "Shocking",
			description = "Try not to get electrocuted whilst clearing 2 worlds with the following mutators:",
			mutators = {3, 16, 6, -1}
		},
		{
			name = "Novice Adventurer",
			description = "Explore and clear 2 worlds over world 10."
		},
		{
			name = "The Undead Rise",
			description = "Clear this world using the following mutators:",
			mutators = {4, 19, -1}
		},
		{
			name = "British Summer Time",
			description = "Pack your coat and your shorts, you will need both when clearing this world.",
			mutators = {7, 8, -1}
		},
		{
			name = "Bug Squasher",
			description = "Weevil your way through worlds and squash 50 Spiders."
		},
		{
			name = "Instability",
			description = "Avoid the unstable rifts and clear 5 worlds with the following mutators:",
			mutators = {21, 20, -1}
		},
		{
			name = "Automata Adjustment",
			description = "Kill 50 automata and teach them some respect while using the following mutators:",
			mutators = {-1, -1, -1}
		}
	},

	-- Silver challenges
	{
		{
			name = "Arachnophobia",
			description = "Face your fears and kill 50 spiders with the following mutators:",
			mutators = {-1, -1}
		},
		{
			name = "Experienced World Traveller",
			description = "Clear 10 worlds over world 50."
		},
		{
			name = "Zones",
			description = "Clear 3 worlds with the following mutators:",
			mutators = {14, 15, -1}
		},
		{
			name = "Experienced Adventurer",
			description = "Explore and clear 2 worlds over world 75."
		},
		{
			name = "Hella Mental",
			description = "Defeat 50 elementals with the following mutators:",
			mutators = {2, 8, 6, 9, 7}
		},
		{
			name = "Demon Slayer",
			description = "Hunt down and slay 50 Demons on world 50 or above."
		},
		{
			name = "Starved",
			description = "Try not to starve to death whilst clearing 5 worlds with the following mutators:",
			mutators = {18, 14, 13, -1}
		},
		{
			name = "Shelve The Elves",
			description = "Kill 50 elves while using the following mutators.",
			mutators = {-1, -1, -1}
		}
	},

	-- Gold challenges
	{
		{
			name = "A Quick Trip to Hell",
			description = "Enter hell and slay 50 demons with the following mutators:",
			mutators = {14, 7, -1}
		},
		{
			name = "Master World Traveller",
			description = "Clear 15 worlds over world 100."
		},
		{
			name = "Stardust Crusade",
			description = "Stand against the undead and defeat 50 of them using the following mutators:",
			mutators = {23, -1}
		},
		{
			name = "Just Keep Moving",
			description = "Stopping here could prove deadly. Clear 5 worlds with the following mutators:",
			mutators = {3, 18, 14, 9, -1}
		},
		{
			name = "Master Adventurer",
			description = "Explore and clear 2 worlds over world 125."
		},
		{
			name = "The Floor is Lava",
			description = "Burning feet? Move fast and clear 5 worlds with the following mutators:",
			mutators = {2, 7, 1, -1}
		},
		{
			name = "Un-undead The Undead",
			description = "Kill 50 Undead on world 100 or above."
		},
		{
			name = "Knightmare",
			description = "Overthrow 50 knights using the following mutators:",
			mutators = {-1, -1, -1}
		}
	}
}

p.mutators = {
	[-1] = {
		name = "Random",
		description = "A random mutator will be selected for this challenge."
	},
	{
		name = "Explosive",
		description = "Enemies explode on death, dealing damage to everything around them."
	},
	{
		name = "Combustion",
		description = "Some enemies will spawn patches of fire around them. Don't get burned!"
	},
	{
		name = "Static",
		description = "The longer you stand still, the more damage you'll take! Simples!"
	},
	{
		name = "Hydra",
		description = "Killing some enemies will cause them to erupt into smaller versions of themselves!"
	},
	{
		name = "Power Grows",
		description = "Killing an enemy has a chance to buff some of your stats!"
	},
	{
		name = "Electric",
		description = "Attacking an enemy has a chance to trigger an electric surge, dealing damage and jumping to nearby enemies."
	},
	{
		name = "Volcanic",
		description = "Some enemies will spawn volcanic eruptions around them."
	},
	{
		name = "Freezing",
		description = "Some enemies will spawn freezing balls around them, get caught and you'll get frozen!"
	},
	{
		name = "Rockfall",
		description = "Some enemies will spawn rockfalls around them, don't get crushed!"
	},
	{
		name = "Die Together",
		description = "Some enemies are now linked by the power of friendship. They must both be below 10% hp before they can die."
	},
	{
		name = "Protect",
		description = "Some enemies are now protecting others, the protected enemies cannot be harmed until their protector has died."
	},
	{
		name = "Feeling Pumped",
		description = "You have a 25% chance on hit to feel EPIC, gaining unlimited adrenaline for the next 10 seconds, but minimal combat XP."
	},
	{
		name = "Hungry",
		description = "Food heals for half the normal amount."
	},
	{
		name = "Zone of Suffering",
		description = "Conjures zones of suffering. They will deplete your summoning points, then your prayer points and then your lifepoints."
	},
	{
		name = "Zone of Restoration",
		description = "Conjures zones of restoration. They will restore your summoning points, then your prayer points and then your lifepoints."
	},
	{
		name = "Charged",
		description = "Collect electric orbs to deal AoE damage to enemies. Damage dealt is increased with more charges."
	},
	{
		name = "Blood Money",
		description = "Enemies bleed anima currency when you damage them."
	},
	{
		name = "Catastrophe",
		description = "Evil Bob is hunting you down to feast on your summoning points, your prayer points and then your run energy! Leg it!"
	},
	{
		name = "Zombie Apocalypse",
		description = "Defeating an enemy can summon a terrifying undead brood."
	},
	{
		name = "Laser Lodestones",
		description = "Unstable crystal shards appear around the world. Touch them to create barriers between them that will harm you and the enemy."
	},
	{
		name = "Unstable Rifts",
		description = "Rifts appear around the world which will teleport you to other rifts."
	},
	{
		name = "Vampyric",
		description = "You will heal a small amount of life each time you damage an enemy."
	},
	{
		name = "Leeching",
		description = "Your opponents will heal a small amount of life each time they damage you."
	},
	{
		name = "Honourable",
		description = "You deal more damage to adjacent enemies and take more damage from enemies at range."
	}
}

return p