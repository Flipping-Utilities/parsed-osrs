local p = {};

local function withPoints(points, tbl)
	for _, v in pairs(tbl) do
		v.points = points;
	end
	return tbl;
end

p.one_point = withPoints(1, {
	{
		location = "[[Mage Training Arena]]",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS mta.png|160px]]",
	},
    {
		location = "[[Al Kharid]]",
		requirement = "None",
		disguise = "Cactus",
		map = "[[File:PHS al k.png|160px]]",
	},
	{
		location = "[[Kharidian Desert]]<br/>(SW of the [[Kalphite Hive]])",
		requirement = "None",
		disguise = "Cactus",
		map = "[[File:PHS kq.png|160px]]",
	},
	{
		location = "[[Kharidian Desert]]<br/>(East of the [[Bandit Camp lodestone|lodestone]])",
		requirement = "None",
		disguise = "Cactus",
		map = "[[File:PHS smokey.png|160px]]",
	},
	{
		location = "[[Lumbridge Swamp]]",
		requirement = "None",
		disguise = "Toadstool",
		map = "[[File:PHS lum.png|160px]]",
	},
	{
		location = "[[Draynor Manor]]",
		requirement = "None",
		disguise = "Crate",
		map = "[[File:PHS dray.png|160px]]",
	},
	{
		location = "[[Fort Forinthry]]",
		requirement = "None",
		disguise = "Crate",
		map = "[[File:PHAS_Fort_Forinthry.png|160px]]",
	},
	{
		location = "[[Mudskipper Point]]",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS mudskip.png|160px]]",
	},
	{
		location = "[[Death Plateau (location)|Death Plateau]]",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS death.png|160px]]",
	},
	{
		location = "East of [[White Wolf Mountain]]",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS wwm.png|160px]]",
	},
	{
		location = "[[Entrana]]",
		requirement = "None",
		disguise = "Barrel",
		map = "[[File:PHS entrana.png|160px]]",
	},
	{
		location = "[[Musa Point]]",
		requirement = "None",
		disguise = "Crate",
		map = "[[File:PHS musa.png|160px]]",
	},
	{
		location = "[[Brimhaven]]<br/>([[Karamja north-west mine|Horseshoe mine]])",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS brim.png|160px]]",
	},
	{
		location = "Central [[Karamja]]<br/>(North of [[Tai Bwo Wannai mine|Nature altar mine]])",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS c kara.png|160px]]",
	},
	{
		location = "East [[Karamja]]",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS e kara.png|160px]]",
	},
	{
		location = "[[Rellekka]]",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS rellekka.png|160px]]",
	},
	{
		location = "[[Tree Gnome Stronghold]]",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS gnome shold.png|160px]]",
	},
	{
		location = "[[Gnome Maze]]",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS gnome maze.png|160px]]",
	},
	{
		location = "[[Castle Wars]]",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS cw bush.png|160px]]",
	},
	{
		location = "[[Witchaven]]",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS witch.png|160px]]",
	},
	{
		location = "[[McGrubor's Wood]]",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS mcgrub.png|160px]]",
	},
	{
		location = "East [[Feldip Hills]]<br/>(SE of [[Gu'Tanoth]])",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS feldip.png|160px]]",
	},
	{
		location = "[[Port Khazard]]",
		requirement = "None",
		disguise = "Barrel",
		map = "[[File:PHS port k.png|160px]]",
	},
	{
		location = "[[Eagles' Peak (location)|Eagles' Peak]]",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS eagles.png|160px]]",
	},
	{
		location = "North of [[Observatory]]",
		requirement = "None",
		disguise = "Crate",
		map = "[[File:PHS observe.png|160px]]",
	},
	{
		location = "[[Ice Mountain]]",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS ice.png|160px]]",
	},
	{
		location = "[[Lighthouse]]",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS light.png|160px]]",
	},
	{
		location = "NW of [[Ardougne]]<br/>(South of [[charm sprite]]s)",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS nw ard.png|160px]]",
	},
	{
		location = "[[Wizards' Tower]]",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS wizard.png|160px]]",
	},
	{
		location = "[[Barbarian Outpost]]",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS barb.png|160px]]",
	},
	{
		location = "[[Goblin Village]]",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS goblin.png|160px]]",
	},
	{
		location = "[[Dorgesh-Kaan]]<br/>(Main level)",
		requirement = "Completed [[Death to the Dorgeshuun]]",
		disguise = "Barrel",
		map = "[[File:PHS dorgesh.png|160px]]",
	},
	{
		location = "[[Zanaris]]",
		requirement = "Completed [[Lost City]]",
		disguise = "Toadstool",
		map = "[[File:PHS zanaris.png|160px]]",
	},
	{
		location = "[[City of Um]]",
		requirement = "Completed [[Necromancy!]]",
		disguise = "Barrel",
		map = "Coming Soon" --"[[File:PHS smokey.png|160px]]",
	},
	{
		location = "[[Hollow Hill]]",
		requirement = "Started [[Visions of Havenhythe]]",
		disguise = "Rock",
		map = "Coming Soon" --"[[File:PHS smokey.png|160px]]",
	},
	{
		location = "[[Shrine of Inanna]]",
		requirement = "Started [[Visions of Havenhythe]]",
		disguise = "Bush",
		map = "[[File:PHAS_Shrine_of_Inanna.png|160px]]",
	},
	{
		location = "[[Varrock Dig Site]]",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS digsite.png|160px]]",
	},
	
});

p.two_point = withPoints(2, {
	{
		location = "SE [[Tirannwn]]<br/>([[Lletya]])",
		requirement = "Started [[Mourning's End Part I]]<br/>or<br/>Started [[The Prisoner of Glouphrie]]",
		disguise = "Toadstool",
		map = "[[File:PHS lletya.png|160px]]",
	},
	{
		location = "SW [[Tirannwn]]<br/>(North of [[Tyras Camp]])",
		requirement = "Started [[Regicide]]",
		disguise = "Toadstool",
		map = "[[File:PHS tyras.png|160px]]",
	},
	{
		location = "NW [[Tirannwn]]<br/>(South of the [[Elf Camp]])",
		requirement = "Started [[Regicide]]",
		disguise = "Toadstool",
		map = "[[File:PHS elf camp.png|160px]]",
	},
	{
		location = "North [[Sophanem]]",
		requirement = "Started [[Icthlarin's Little Helper]]<br/>or<br/>[[Jalsavrah Pyramid|Jalsavrah]] teleport of [[Pharaoh's sceptre]]",
		disguise = "Cactus",
		map = "[[File:PHS soph.png|160px]]",
	},
	{
		location = "South [[Sophanem]]",
		requirement = "Started [[Icthlarin's Little Helper]]<br/>or<br/>[[Jalsavrah Pyramid|Jalsavrah]] teleport of [[Pharaoh's sceptre]]",
		disguise = "Cactus",
		map = "[[File:PHS s soph.png|160px]]",
	},
	{
		location = "[[Jiggig]]<br/>(South of [[Castle Wars]])",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS jiggig.png|160px]]",
	},
	{
		location = "[[Port Phasmatys]]",
		requirement = "None",
		disguise = "Barrel",
		map = "[[File:PHS port p.png|160px]]",
	},
	{
		location = "East of [[Canifis]]<br/>(East [[Haunted Woods]])",
		requirement = "None",
		disguise = "Crate",
		map = "[[File:PHS canifis crate.png|160px]]",
	},
	{
		location = "East of [[Canifis]]<br/>(Central [[Haunted Woods]])",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS canifis bush.png|160px]]",
	},
	{
		location = "Central [[Mort Myre Swamp]]",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS mort bush.png|160px]]",
	},
	{
		location = "West [[Mort Myre Swamp]]",
		requirement = "None",
		disguise = "Toadstool",
		map = "[[File:PHS mort toad.png|160px]]",
	},
	{
		location = "[[Wilderness]]<br/>([[Lava Maze]])",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS lava.png|160px]]",
	},
	{
		location = "[[Wilderness]]<br/>(North of [[King Black Dragon|KBD]])",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS n kbd.png|160px]]",
	},
	{
		location = "[[Wilderness]]<br/>([[Scorpion Pit]])",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS scorp.png|160px]]",
	},
	{
		location = "[[Wilderness]]<br/>(South of [[Wilderness Crater|central volcano]])",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS sc.png|160px]]",
	},
	{
		location = "[[Lunar Isle]]",
		requirement = "Started [[Lunar Diplomacy]]",
		disguise = "Rock",
		map = "[[File:PHS lunar.png|160px]]",
	},
	{
		location = "North of [[Neitiznot]]<br/>(Northern grassy isle)",
		requirement = "Started [[The Fremennik Isles]]",
		disguise = "Bush",
		map = "[[File:PHS neit bush.png|160px]]",
	},
	{
		location = "West of [[Jatizso]]<br/>(Snowy isle N of [[Neitiznot]])",
		requirement = "Started [[The Fremennik Isles]]",
		disguise = "Bush",
		map = "[[File:PHS jat bush.png|160px]]",
	},
	{
		location = "[[Neitiznot]]",
		requirement = "Started [[The Fremennik Isles]]",
		disguise = "Rock",
		map = "[[File:PHS neit rock.png|160px]]",
	},
	{
		location = "North of [[Jatizso]]<br/>(Snowy isle N of Jatizso)",
		requirement = "Started [[The Fremennik Isles]]",
		disguise = "Rock",
		map = "[[File:PHS jat rock.png|160px]]",
	},
	{
		location = "[[Miscellania]]",
		requirement = "Completed [[The Fremennik Trials]]",
		disguise = "Bush",
		map = "[[File:PHS misc.png|160px]]",
	},
	{
		location = "North [[Ape Atoll]]",
		requirement = "Started [[Monkey Madness]]",
		disguise = "Bush",
		map = "[[File:PHS ape bush.png|160px]]",
	},
	{
		location = "South [[Ape Atoll]]",
		requirement = "Started [[Monkey Madness]]",
		disguise = "Barrel",
		map = "[[File:PHS ape barrel.png|160px]]",
	},
	{
		location = "[[Mos Le'Harmless]]",
		requirement = "Completed [[Cabin Fever]]",
		disguise = "Barrel",
		map = "[[File:PHS mos.png|160px]]",
	},
	{
		location = "[[Dragontooth Island]]",
		requirement = "Started [[The Restless Ghost]]",
		disguise = "Crate",
		map = "[[File:PHS dtooth.png|160px]]",
	},
	{
		location = "[[Kharidian Desert]]<br/>(North of [[Nardah]])",
		requirement = "None",
		disguise = "Cactus",
		map = "[[File:PHS nardah.png|160px]]",
	},
	{
		location = "[[Wilderness]]<br/>(SW of [[King Black Dragon|KBD]])",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS sw kbd.png|160px]]",
	},
	{
		location = "East [[Mort Myre Swamp]]",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS mort rock.png|160px]]",
	},
	{
		location = "NE [[Tirannwn]]<br/>(E of [[Prifddinas]] south gate)",
		requirement = "Started [[Regicide]]",
		disguise = "Rock",
		map = "[[File:PHS se prif.png|160px]]",
	},
	{
		location = "SW of [[Castle Wars]]<br/>([[Chompy bird|Chompy]] hunting area)",
		requirement = "None",
		disguise = "Rock",
		map = "[[File:PHS cw rock.png|160px]]",
	},
	{
		location = "[[Feldip Hills]] Hunter Area<br/>(North of [[Oo'glog]])",
		requirement = "None",
		disguise = "Bush",
		map = "[[File:PHS ooglog.png|160px]]",
	},
	{
		location = "[[Piscatoris Hunter area]]",
		requirement = "None",
		disguise = "Crate",
		map = "[[File:PHS pisc.png|160px]]",
	},
	{
		location = "[[Keldagrim]]",
		requirement = "Started [[The Giant Dwarf]]",
		disguise = "Rock",
		map = "[[File:PHS kelda.png|160px]]",
	},
	{
		location = "[[Kharidian Desert]]<br/>(Near the [[T.A.R.D.I.S.|TARDIS]])",
		requirement = "None",
		disguise = "Cactus",
		map = "[[File:PHS tardis.png|160px]]",
	},
});

p.well_order = { "Falador", "Ardougne", "Musa", "Rimmington", "Varrock", "Rellekka", "Havenhythe", 
"Falador", "Ardougne", "Musa", "Rimmington", "Varrock", "Rellekka", "Havenhythe", 
"Falador", "Ardougne", "Musa", "Rimmington", "Varrock", "Rellekka", "Havenhythe", 
"Falador", "Ardougne", "Musa", "Rimmington", "Varrock", "Rellekka", "Havenhythe", 
"Falador", "Ardougne", "Falador", "Ardougne", "Musa", "Rimmington", "Rellekka", "Rellekka", "Havenhythe" };

p.ghost = {
	location = "Any 1-pt [[Penguin Hide and Seek/1-point penguin spawn locations|location]]",
	requirement = "Started [[Desert Treasure]]<br/>and<br/>Completed [[Some Like It Cold]]",
	disguise = "Invisible",
	map = "N/A",
	points = 3,
};

p.well_description = withPoints(1, {
	Ardougne = {
		location = "[[Well (Manor Farm)|Ardougne well]]",
		requirement = "Completed [[Hunt for Red Raktuber]]",
		disguise = "Polar Bear",
		map = "[[File:PHS ardy bear.png|160px]]",
	},
	Falador = {
		location = "[[Well (Falador)|Falador well]]",
		requirement = "Completed [[Hunt for Red Raktuber]]",
		disguise = "Polar Bear",
		map = "[[File:PHS fally bear.png|160px]]",
	},
	Musa = {
		location = "[[Well (Musa Point)|Musa Point well]]",
		requirement = "Completed [[Hunt for Red Raktuber]]",
		disguise = "Polar Bear",
		map = "[[File:PHS musa bear.png|160px]]",
	},
	Rellekka = {
		location = "[[Well (Rellekka)|Rellekka well]]",
		requirement = "Completed [[Hunt for Red Raktuber]]",
		disguise = "Polar Bear",
		map = "[[File:PHS rellekka bear.png|160px]]",
	},
	Rimmington = {
		location = "[[Well (Rimmington)|Rimmington well]]",
		requirement = "Completed [[Hunt for Red Raktuber]]",
		disguise = "Polar Bear",
		map = "[[File:PHS rimmy bear.png|160px]]",
	},
	Varrock = {
		location = "[[Well (Varrock)|Varrock well]]",
		requirement = "Completed [[Hunt for Red Raktuber]]",
		disguise = "Polar Bear",
		map = "[[File:PHS varry bear.png|160px]]",
	},
	Havenhythe = {
        location = "[[Well_(Marigold_Farm)|Marigold Farm well]]",
        requirement = "Completed [[Hunt for Red Raktuber]], and started [[Visions of Havenhythe]]",
        disguise = "Polar Bear",
        map = "Coming Soon" --"[[File:PHS havenhythe bear.png|160px]]",
    },
	
});

return p;