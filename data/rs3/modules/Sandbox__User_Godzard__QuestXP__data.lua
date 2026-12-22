-- Module:Sandbox/User:Godzard/QuestXP/data
-- Values the wiki's structured data can't give, taken from each quest's rewards text.
-- Key = quest page name. All fields optional:
--   fixed        = { {skill, xp}, ... }  replaces the wiki's fixed XP (where it double-counts)
--   lamp         = text for the Lamp XP column (choose-a-skill lamps, tomes, books)
--   lamp_xp      = number to sort by: total XP if every lamp is used
--   scaling      = text for the Scaling XP column (XP depends on your level)
--   scaling_sort = number to sort by: how many scaling rewards
--   unlocks      = short summary (replaces the auto summary)
--   post         = one-off post-quest rewards, shown marked † in the column given by col:
--                  { col = 'fixed', skill = 'Prayer', xp = 3000, note = "..." }
--                  { col = 'lamp' or 'scaling', text = "...", xp = 1000, note = "..." }
--   lamp = ''    = hide lamps from wiki data (e.g. when they're all post-quest)
-- Repeatable XP (minigames, weekly claims) goes in unlocks, not the XP columns.
-- Level in brackets = minimum level in the chosen skill.

-- Built fresh each time, so loadData sees no shared tables
local function minas()
	return { col = 'lamp', text = "1,000 (20+)", xp = 1000, note = "Historian Minas, Varrock Museum" }
end

return {
	-- Lamps the wiki only describes in text -------------------------------
	["Shield of Arrav"] = { lamp = '', post = { minas() } },
	["Merlin's Crystal"] = { lamp = '', post = { minas() } },
	["Making History"] = { lamp = '', post = { minas() } },
	["Defender of Varrock"] = { lamp = '', post = { minas() } },
	["Monkey Madness"] = {
		lamp = '',
		post = { { col = 'lamp', text = "110,000: 35,000 × 2 and 20,000 × 2 (Att/Def or Str/Con pairs)",
			xp = 110000, note = "King Narnode and Daero" } },
		unlocks = "Ape Atoll; dragon scimitar; monkey greegrees",
	},
	["Legends' Quest"] = {
		lamp = "4 × 7,650 (choice of 12 skills)", lamp_xp = 30600,
		unlocks = "Legends' Guild; dragon square shield; Kharazi Jungle",
	},
	["One Small Favour"] = {
		lamp = "2 × 10,000 (30+)", lamp_xp = 20000,
		unlocks = "Steel key ring; Guthix rest; glider to Feldip Hills",
	},
	["Troll Stronghold"] = {
		lamp = "2 × 10,000 (30+)", lamp_xp = 20000,
		unlocks = "Trollheim; God Wars Dungeon",
	},
	["The Tourist Trap"] = { lamp = "2 × 4,650 (Agility, Fletching, Smithing or Thieving)", lamp_xp = 9300 },
	["A Tail of Two Cats"] = { lamp = "2 × 2,500 (30+)", lamp_xp = 5000 },
	["Legacy of Seergaze"] = { lamp = "3 × 2,500 tome (35+)", lamp_xp = 7500 },
	["Learning the Ropes (historical)"] = { lamp = "2 × 250", lamp_xp = 500 },
	["Meeting History"] = { lamp = "2,500 tome, up to 3 skills (25+)", lamp_xp = 2500 },
	["Recipe for Disaster: Defeating the Culinaromancer"] = { lamp = "20,000 (50+)", lamp_xp = 20000 },
	["One Foot in the Grave (miniquest)"] = { lamp = "10,000 Magic (text only)", lamp_xp = 10000 },
	["While Guthix Sleeps"] = {
		lamp = "4 × 100,000 (65+)", lamp_xp = 400000,
		unlocks = "Tormented demons; Black Knights' Catacombs",
	},
	["Myths of the White Lands"] = { lamp = "500", lamp_xp = 500 },
	["The World Wakes"] = {
		lamp = "3 × 100,000 (75+, different skills)<br>3 × 50,000 combat (65+)", lamp_xp = 450000,
		unlocks = "4 ultimate abilities; Guthixian ruins",
	},
	["Koschei's Troubles (miniquest)"] = { lamp = "30,000 (75+)", lamp_xp = 30000 },
	["The Lord of Vampyrium"] = { lamp = "3 × 75,000 tome (75+)", lamp_xp = 225000 },
	["River of Blood"] = { lamp = "3 × 75,000 tome (75+)", lamp_xp = 225000 },
	["Sliske's Endgame"] = {
		lamp = "5 × 250,000 (85+)", lamp_xp = 1250000,
		post = { { col = 'scaling', text = "Medium prismatic lamp", note = "replay the quest" } },
		unlocks = "Catalyst fragments; Ring of Whispers; Necklace of Shadows",
	},
	["Extinction"] = {
		lamp = "4 × 175,000 (75+)", lamp_xp = 700000,
		unlocks = "Dream of Iaia; Anachronia Dinosaur Farm teleports",
	},
	["Tales of the God Wars (miniquest)"] = {
		lamp = "30,000 lamp + 5,000 each Strength, Summoning, Divination, Slayer", lamp_xp = 50000,
	},
	["Tales of Nomad (miniquest)"] = { lamp = "3 × 1,500", lamp_xp = 4500 },
	["Violet is Blue"] = { lamp = "3 × 1,000", lamp_xp = 3000, unlocks = "Yeti Town" },
	["Violet is Blue Too"] = { lamp = "3 × 4,000", lamp_xp = 12000 },
	["Succession"] = { lamp = "50,000 combat + 60,000 prismatic (60+)", lamp_xp = 110000 },
	["Rune Mythos"] = {
		lamp = "250 Runecrafting", lamp_xp = 250,
		unlocks = "Necromancy runecrafting and incantations; City of Um Teleport",
	},
	["Beneath Scabaras' Sands"] = {
		fixed = { { 'Slayer', 100000 }, { 'Archaeology', 100000 } },
		lamp = "75,000 combat (75+)", lamp_xp = 75000,
		post = { { col = 'fixed', skill = 'Prayer', xp = 40000, note = "consecrate the keris from Scabaras" } },
	},
	["Eclipse of the Heart"] = {
		lamp = "4 × 250,000 (85+)", lamp_xp = 1000000,
		unlocks = "Amascut boss; four demigod boons",
	},
	["A Christmas Reunion"] = { lamp = "5,000 prismatic", lamp_xp = 5000 },
	["Cold Front"] = { lamp = "3 × 1,500", lamp_xp = 4500 },
	["Corporate Egg-spionage"] = { lamp = "5,000 Thieving", lamp_xp = 5000 },
	["Secrets of Amberfell"] = { lamp = "2,500 combat (30+)", lamp_xp = 2500 },
	["Shades of Mort'ton"] = {
		lamp = '',
		post = { { col = 'fixed', skill = 'Herblore', xp = 335, note = "diary to the Apothecary" } },
	},
	["Observatory Quest"] = {
		fixed = { { 'Crafting', 2250 } },
		lamp = "875 combat (only for some star signs)", lamp_xp = 0,
	},

	-- Wiki data counts these lamps once (or twice); real totals here ------
	["The Temple at Senntisten"] = {
		lamp = "23,000 any (50+)<br>2 × 20,000 combat (50+)", lamp_xp = 63000,
		unlocks = "Ancient Curses; Altar of Zaros; Ghorrock",
	},
	["The Fremennik Isles"] = {
		lamp = "2 × 10,000 (Str/Att/Def/Con)", lamp_xp = 20000,
		unlocks = "Helm of Neitiznot; Neitiznot and Jatizso mines",
	},
	["Contact!"] = {
		lamp = "2 × 7,000 combat or Summoning", lamp_xp = 14000,
		unlocks = "Keris; Sophanem bank",
	},
	["Demon Slayer"] = { lamp = "3 × 500 combat", lamp_xp = 1500 },
	["The Darkness of Hallowvale"] = {
		lamp = "3 × 2,000 tome (30+)", lamp_xp = 6000,
		unlocks = "Meiyerditch",
	},
	["Glorious Memories"] = { lamp = "3 × 5,000 combat tome (40+)", lamp_xp = 15000 },
	["Blood Runs Deep"] = { lamp = "3 × 150,000 combat or Prayer (75+)", lamp_xp = 450000 },
	["The Branches of Darkmeyer"] = {
		lamp = "3 × 50,000 tome (60+)", lamp_xp = 150000,
		unlocks = "Darkmeyer; Drakan's medallion; blisterwood weapons",
	},
	["Children of Mah"] = {
		lamp = "3 × 100,000 journal (75+)", lamp_xp = 300000,
		unlocks = "Nightmares; Shard of Mah",
	},
	["Death Plateau"] = {
		lamp = "3 × 100", lamp_xp = 300,
		post = { { col = 'lamp', text = "15 × 180", xp = 2700, note = "5 supply runs to the Ambush Commander" } },
	},
	["Carnillean Rising"] = { lamp = "2 × 1,500 (30+)", lamp_xp = 3000 },
	["Dimension of Disaster"] = { lamp = "30,000 + 15,000 combat", lamp_xp = 45000 },
	["Ritual of the Mahjarrat"] = {
		fixed = { { 'Agility', 110000 }, { 'Crafting', 40000 }, { 'Mining', 40000 } },
		post = { { col = 'fixed', skill = 'Prayer', xp = 3000, note = "talk to Arrav at the ritual site" } },
		lamp = "3 × 80,000 (72+)", lamp_xp = 240000,
		unlocks = "Akrisae; banite and Tune Bane; Glacor Cave; Storm of Armadyl",
	},
	["The Void Stares Back"] = { lamp = "2 × 50,000 combat (75+, not Necromancy/Constitution)", lamp_xp = 100000 },
	["One of a Kind"] = {
		lamp = "10,000 bonus XP (choice, mysterious statues)", lamp_xp = 10000,
		unlocks = "Dragontooth Island; celestial dragons; 25,000 bonus XP after Ritual of the Mahjarrat",
	},
	["Mahjarrat Memories (miniquest)"] = {
		fixed = { { 'Divination', 375000 } },
		lamp = "150,000 bonus Divination XP", lamp_xp = 150000,
	},
	["Elemental Workshop III"] = { fixed = { { 'Smithing', 8500 }, { 'Defence', 8500 } } },

	-- Scaling XP (amount depends on your level) ---------------------------
	["Swept Away"] = { scaling = "10 goulash (10 × level each)", scaling_sort = 10 },
	["A Shadow over Ashdale"] = { scaling = "3 black pearls (large star bonus XP)", scaling_sort = 3 },
	["Broken Home"] = { scaling = "Small XP lamp (more on replay)", scaling_sort = 1 },
	["Benedict's World Tour (miniquest)"] = { scaling = "3 small + 2 large XP lamps", scaling_sort = 5 },
	["Ghosts from the Past (miniquest)"] = { scaling = "Medium XP lamp (choice)", scaling_sort = 1 },
	["Final Destination (miniquest)"] = { scaling = "Large combat XP lamp", scaling_sort = 1 },
	["Rebuilding Edgeville (miniquest)"] = { scaling = "Dragonkin lamp", scaling_sort = 1 },
	["Once Upon a Time in Gielinor: Fortunes"] = { scaling = "Medium XP lamp", scaling_sort = 1 },
	["Once Upon a Time in Gielinor: Foreshadowing"] = { scaling = "Medium XP lamp", scaling_sort = 1 },
	["Once Upon a Time in Gielinor: Flashback"] = { scaling = "Medium XP lamp", scaling_sort = 1 },
	["Once Upon a Time in Gielinor: Finale"] = { scaling = "Medium XP lamp", scaling_sort = 1 },
	["Eye of Het I"] = { scaling = "Medium XP lamp", scaling_sort = 1 },
	["Eye of Het II"] = { scaling = "Medium XP lamp", scaling_sort = 1 },
	["The Needle Skips"] = { scaling = "Small XP lamp", scaling_sort = 1 },
	["Aftermath"] = { scaling = "Small XP lamp", scaling_sort = 1 },
	["Civil War I (miniquest)"] = { scaling = "Small XP lamp", scaling_sort = 1 },
	["Civil War II (miniquest)"] = { scaling = "Small XP lamp", scaling_sort = 1 },
	["Civil War III (miniquest)"] = { scaling = "Small XP lamp", scaling_sort = 1 },
	["Curse of the Black Stone"] = { scaling = "3 huge XP lamps", scaling_sort = 3 },
	["Desperate Times"] = { scaling = "Huge XP lamp", scaling_sort = 1 },
	["The Prisoner of Glouphrie"] = {
		post = { { col = 'scaling', text = "Farming lamp", note = "89 Farming, Prifddinas spirit tree" } },
	},

	-- Unlock summaries for quests whose reward lists are long --------------
	["Lost City"] = { unlocks = "Zanaris; dragon longsword and dagger; cosmic runes" },
	["Dragon Slayer"] = { unlocks = "Crandor; rune platebody and anti-dragon shield" },
	["Recipe for Disaster"] = { unlocks = "Culinaromancer's Chest (Barrows gloves); Ape Atoll Teleport" },
	["Desert Treasure"] = { unlocks = "Ancient Magicks; ancient staff; Smoke Dungeon" },
	["Lunar Diplomacy"] = {
		fixed = { { 'Magic', 5000 }, { 'Runecrafting', 5000 } },
		unlocks = "Lunar Isle and Lunar Spells; Astral altar; 10,338 Magic after Swept Away",
	},
	["Heroes' Quest"] = { unlocks = "Heroes' Guild; dragon battleaxe and mace" },
	["A Fairy Tale II - Cure a Queen"] = { unlocks = "Fairy ring network" },
	["A Fairy Tale III - Battle at Ork's Rift"] = { unlocks = "Fairy rings without a staff; Zanaris Market; gardeners weed patches" },
	["Plague's End"] = { unlocks = "Prifddinas" },
	["Regicide"] = { unlocks = "Isafdar; Port Tyras; dragon halberd" },
	["Mourning's End Part II"] = { unlocks = "Death altar; dark beasts" },
	["Fate of the Gods"] = { unlocks = "Freneskae; Shard of Zaros" },
	["The Elder Kiln"] = { unlocks = "Fight Kiln; Tokkul-Zo" },
	["The Brink of Extinction"] = { unlocks = "Fight Cauldron; obsidian armour" },
	["Smoking Kills"] = { unlocks = "Sumona; full Slayer points; slayer helmet" },
	["Eadgar's Ruse"] = { unlocks = "Trollheim Teleport; goutweed" },
	["Nature Spirit"] = { unlocks = "Mort Myre Swamp; silver sickle; Altar of Nature" },
	["In Aid of the Myreque"] = { unlocks = "Burgh de Rott; Temple Trekking" },
	["Dwarf Cannon"] = { unlocks = "Dwarf multicannon; cannonballs" },
	["Horror from the Deep"] = { unlocks = "Lighthouse dagannoths; god books" },
	["Waterfall Quest"] = { unlocks = "Waterfall Dungeon" },
	["Enlightened Journey"] = { unlocks = "Balloon transport" },
	["The Grand Tree"] = { unlocks = "Gnome gliders; Grand Tree mine and spirit tree" },
	["Tree Gnome Village"] = { unlocks = "Spirit trees" },
	["The Fremennik Trials"] = { unlocks = "Rellekka, Miscellania, Waterbirth; Fremennik helms and armour" },
	["Rocking Out"] = { unlocks = "Free Brimhaven Agility Arena; Rock Island Prison" },
	["King of the Dwarves"] = { unlocks = "Lava Flow Mine; royal dwarven gravestone" },
	["Birthright of the Dwarves"] = { unlocks = "Chaos giants; dragon battlestaff, warhammer and throwing axes" },
	["Summer's End"] = { unlocks = "Spirit shields; Corporeal Beast" },
	["Swan Song"] = { unlocks = "Piscatoris Fishing Colony (monkfish)" },
	["The Light Within"] = { unlocks = "Seren spells and prayers; Tarddiad" },
	["Hero's Welcome"] = { unlocks = "Adamant dragons; Abomination; +5% runes" },
	["Archaeology 101"] = { unlocks = "Archaeology skill" },
	["Necromancy!"] = { unlocks = "Necromancy abilities" },
	["New Foundations"] = { unlocks = "Fort Forinthry" },
	["The Jack of Spades"] = { unlocks = "Menaphos; Shifting Tombs" },
	["Icthlarin's Little Helper"] = { unlocks = "Sophanem; catspeak amulet" },
	["Death to the Dorgeshuun"] = { unlocks = "Dorgesh-Kaan; H.A.M. storerooms" },
	["Song from the Depths"] = { unlocks = "Remora's necklace (QBD teleport)" },
	["One Piercing Note"] = { unlocks = "Devotion and Sacrifice abilities; Citharede robes" },
	["The Dig Site"] = { unlocks = "Codex Ultimatus abilities (75 Magic/Ranged, 91 Constitution)" },

	-- Post-quest rewards missing from or mixed into wiki data -------------
	["Tai Bwo Wannai Trio"] = {
		fixed = {},
		post = {
			{ col = 'fixed', skill = 'Fishing', xp = 6500, note = "1,500 for first karambwan vessel + 5,000 from Tiadeche" },
			{ col = 'fixed', skill = 'Cooking', xp = 5000, note = "Tinsay" },
			{ col = 'fixed', skill = 'Attack', xp = 2500, note = "Tamayu" },
			{ col = 'fixed', skill = 'Strength', xp = 2500, note = "Tamayu" },
		},
	},
	["My Arm's Big Adventure"] = {
		fixed = { { 'Herblore', 10000 }, { 'Farming', 5000 } },
		post = { { col = 'fixed', skill = 'Farming', xp = 495, note = "My Arm harvests the goutweed" } },
	},
	["Gower Quest"] = {
		lamp = '',
		post = {
			{ col = 'lamp', text = "250 (F2P skill)", xp = 250, note = "Ian, all F2P skills 10+" },
			{ col = 'lamp', text = "1,500 (F2P skill)", xp = 1500, note = "Paul, all F2P skills 30+" },
			{ col = 'lamp', text = "12,000 (F2P skill)", xp = 12000, note = "Andrew, all F2P skills 50+" },
		},
	},

	-- Repeatable XP moved out of the XP columns into Unlocks ---------------
	["Deadliest Catch"] = {
		fixed = { { 'Fishing', 70000 }, { 'Hunter', 26000 }, { 'Thieving', 8000 } },
		unlocks = "10 Thalassus hunts (46,660 Hunter total); cast nets; 8 deposit boxes",
	},
	["Garden of Tranquillity"] = {
		fixed = { { 'Farming', 5000 } },
		unlocks = "White tree fruit (12 Farming each); ring of charos (a); supercompost",
	},
}