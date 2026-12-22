-- <nowiki>
--[=[
Format explanation

['Collection name'] = {
    drops = { -- Items in this list will show as simple checkboxes
        -- All settings are optional. Items without a droprate need to be handled by a custom handler
        ['Item 1'] = { droprate=<number>, threshold=<number>, HMDroprate=<Hard mode droprate>, image=<image name without the .png>, group=<number, grouped items will be shown together instead of alphabetical ordered> },
        'Item 2',
    },
    params = {
        Duo = { -- Label name of the parameter
            -- Settings for the param in the style of [[RuneScape:Calculators/Form calculators]]
            type = <string>,
            range = <string>,
            default = <string/number>,
            toggles = <string>,
            help = <string>,
            order = <number> -- Order in which this param will be displayed. Params without an order will show after those with an order in alphabetical order
        },
    },
    handler = 'default', -- Handler to use
    genRange = 10000 -- Amount of kills used to calculate the average completion kc
},
]=]



local function findLabeledDrops(drops, label)
	local labeledDrops = ""
	for k, v in pairs(drops) do
		if v.label == label then
			labeledDrops = labeledDrops .. "," .. k
		end
	end
	return labeledDrops
end

-- All drop information is from [[Treasure Trails/Rewards]], with some notable exceptions listed below. The probability for reaching the top-level rare rewards table has been factored out.
local hardDrops = {
    			['Robin Hood hat'] = { droprate=1, group=1000 },
    			['Rune platebody (t)'] = { droprate=1, group=1010},
    			['Rune platelegs (t)'] = { droprate=1, group=1011},
    			['Rune plateskirt (t)'] = { droprate=1, group=1012 },
    			['Rune kiteshield (t)'] = { droprate=1, group=1013 },
    			['Rune kiteshield (t)'] = { droprate=1, group=1014 },
    			['Rune full helm (t)'] = { droprate=1, group=1015 },
    			['Rune platebody (g)'] = { droprate=1, group=1020 },
    			['Rune platelegs (g)'] = { droprate=1, group=1021 },
    			['Rune plateskirt (g)'] = { droprate=1, group=1022 },
    			['Rune kiteshield (g)'] = { droprate=1, group=1023 },
    			['Rune kiteshield (g)'] = { droprate=1, group=1024 },
    			['Rune full helm (g)'] = { droprate=1, group=1025 },
    			['Rune platebody (Zamorak)'] = { droprate=1, group=1030 },
    			['Rune platelegs (Zamorak)'] = { droprate=1, group=1031 },
    			['Rune plateskirt (Zamorak)'] = { droprate=1, group=1032 },
    			['Rune kiteshield (Zamorak)'] = { droprate=1, group=1033 },
    			['Rune kiteshield (Zamorak)'] = { droprate=1, group=1034 },
    			['Rune full helm (Zamorak)'] = { droprate=1, group=1035 },
    			['Rune platebody (Guthix)'] = { droprate=1, group=1040 },
    			['Rune platelegs (Guthix)'] = { droprate=1, group=1041 },
    			['Rune plateskirt (Guthix)'] = { droprate=1, group=1042 },
    			['Rune kiteshield (Guthix)'] = { droprate=1, group=1043 },
    			['Rune kiteshield (Guthix)'] = { droprate=1, group=1044 },
    			['Rune full helm (Guthix)'] = { droprate=1, group=1045 },
    			['Rune platebody (Saradomin)'] = { droprate=1, group=1050 },
    			['Rune platelegs (Saradomin)'] = { droprate=1, group=1051 },
    			['Rune plateskirt (Saradomin)'] = { droprate=1, group=1052 },
    			['Rune kiteshield (Saradomin)'] = { droprate=1, group=1053 },
    			['Rune kiteshield (Saradomin)'] = { droprate=1, group=1054 },
    			['Rune full helm (Saradomin)'] = { droprate=1, group=1055 },
    			['Tan cavalier'] = { droprate=1, group=1060 },
    			['Dark cavalier'] = { droprate=1, group=1061 },
    			['Black cavalier'] = { droprate=1, group=1062 },
    			['Pirate\'s hat'] = { droprate=1, group=1063 },
    			['Rune shield (h1)'] = { droprate=1, group=1070 },
    			['Rune shield (h2)'] = { droprate=1, group=1071 },
    			['Rune shield (h3)'] = { droprate=1, group=1072 },
    			['Rune shield (h4)'] = { droprate=1, group=1073 },
    			['Rune shield (h5)'] = { droprate=1, group=1074 },
    			['Rune shield (h5)'] = { droprate=1, group=1075 },
    			['Blue dragonhide body (t)'] = { droprate=1, group=1080 },
    			['Blue dragonhide chaps (t)'] = { droprate=1, group=1081 },
    			['Blue dragonhide body (g)'] = { droprate=1, group=1082 },
    			['Blue dragonhide chaps (g)'] = { droprate=1, group=1083 },
    			['Enchanted hat'] = { droprate=1, group=1090 },
    			['Enchanted top'] = { droprate=1, group=1091 },
    			['Enchanted robe'] = { droprate=1, group=1092 },
    			['Rune helm (h1)'] = { droprate=1, group=1100 },
    			['Rune helm (h2)'] = { droprate=1, group=1101 },
    			['Rune helm (h3)'] = { droprate=1, group=1102 },
    			['Rune helm (h4)'] = { droprate=1, group=1103 },
    			['Rune helm (h5)'] = { droprate=1, group=1104 },
    			['Amulet of glory (t)'] = { droprate=1, group=1110 },
    			['Blessed dragonhide vambraces (Saradomin)'] = { droprate=1, group=1120 },
    			['Blessed dragonhide body (Saradomin)'] = { droprate=1, group=1121 },
    			['Blessed dragonhide chaps (Saradomin)'] = { droprate=1, group=1122 },
    			['Blessed dragonhide coif (Saradomin)'] = { droprate=1, group=1123 },
    			['Blessed dragonhide vambraces (Guthix)'] = { droprate=1, group=1130 },
    			['Blessed dragonhide body (Guthix)'] = { droprate=1, group=1131 },
    			['Blessed dragonhide chaps (Guthix)'] = { droprate=1, group=1132 },
    			['Blessed dragonhide coif (Guthix)'] = { droprate=1, group=1133 },
    			['Blessed dragonhide vambraces (Zamorak)'] = { droprate=1, group=1140 },
    			['Blessed dragonhide body (Zamorak)'] = { droprate=1, group=1141 },
    			['Blessed dragonhide chaps (Zamorak)'] = { droprate=1, group=1142 },
    			['Blessed dragonhide coif (Zamorak)'] = { droprate=1, group=1143 },
    			['Saradomin stole'] = { droprate=1, group=1150 },
    			['Saradomin crozier'] = { droprate=1, group=1151 },
    			['Guthix stole'] = { droprate=1, group=1160 },
    			['Guthix crozier'] = { droprate=1, group=1161 },
    			['Zamorak stole'] = { droprate=1, group=1170 },
    			['Zamorak crozier'] = { droprate=1, group=1171 },
    			['Rune cane'] = { droprate=1, group=1180 },
    			['Top hat'] = { droprate=1, group=1190 },
    			['Rune platebody (h1)'] = { droprate=1, group=1200 },
    			['Rune platelegs (h1)'] = { droprate=1, group=1201 },
    			['Rune platebody (h2)'] = { droprate=1, group=1210 },
    			['Rune platelegs (h2)'] = { droprate=1, group=1211 },
    			['Rune platebody (h3)'] = { droprate=1, group=1220 },
    			['Rune platelegs (h3)'] = { droprate=1, group=1221 },
    			['Rune platebody (h4)'] = { droprate=1, group=1230 },
    			['Rune platelegs (h4)'] = { droprate=1, group=1231 },
    			['Rune platebody (h5)'] = { droprate=1, group=1240 },
    			['Rune platelegs (h5)'] = { droprate=1, group=1241 },
    			['Armadyl cloak'] = { droprate=1, group=1250 },
    			['Bandos cloak'] = { droprate=1, group=1251 },
    			['Ancient cloak'] = { droprate=1, group=1252 },
    			['Armadyl mitre'] = { droprate=1, group=1253 },
    			['Bandos mitre'] = { droprate=1, group=1254 },
    			['Ancient mitre'] = { droprate=1, group=1255 },
    			['Fox mask'] = { droprate=1/3, group=1260 },
    			['White unicorn mask'] = { droprate=1/3, group=1261 },
    			['Black unicorn mask'] = { droprate=1/3, group=1262 },
    			['Green dragon mask'] = { droprate=1/3, group=1270 },
    			['Blue dragon mask'] = { droprate=1/3, group=1271 },
    			['Red dragon mask'] = { droprate=1/3, group=1272 },
    			-- Note that the drop rate of the Explosive Barrel listed on [[Treasure Trail/Rewards]] is 1/37062, which is inconsistent
    			-- with the value computed using the nested drop table rates listed on that page: 5 * 1/16.0833 * 1/96 * 29/30 * 1/120 = 1/38333.
    			-- Below uses the nested drop table rates, which also gives a consistent value for the Sack of effigies (on the same parent drop table).
    			['Explosive barrel'] = { droprate=29/3600, group=1280, label='broadcast' },
    			['Amulet of fury (t)'] = { droprate=1, group=1290 },
    			['Backstab cape'] = { droprate=1/15, group=1300, label='broadcast' },
    			['Sack of effigies'] = { droprate=1/30, group=1310, label='broadcast' },
    			['Shadow dye'] = { droprate=1/10, group=1320, label='broadcast' },
    			-- barrows dye is nested in the shadow dye drop table: 9/10 * 1/5
    			['Barrows dye'] = { droprate=9/50, group=1330, label='broadcast' },
    			['Rune platebody (Gilded)'] = { droprate=1/11, group=1340, label='gilded' },
    			['Rune platelegs (Gilded)'] = { droprate=1/11, group=1341, label='gilded' },
    			['Rune plateskirt (Gilded)'] = { droprate=1/11, group=1342, label='gilded' },
    			['Rune full helm (Gilded)'] = { droprate=1/11, group=1343, label='gilded' },
    			['Rune kiteshield (Gilded)'] = { droprate=1/11, group=1344, label='gilded' },
    			-- All 12 third age pieces are equally likely, and share one of 11 slots on the same table as gilded:
    			-- 1/11 * 1/12 = 1/132
    			['Third age ranger coif'] = { droprate=1/132, group=1350, label='broadcast' },
    			['Third age ranger body'] = { droprate=1/132, group=1351, label='broadcast' },
    			['Third age ranger chaps'] = { droprate=1/132, group=1352, label='broadcast' },
    			['Third age vambraces'] = { droprate=1/132, group=1353, label='broadcast' },
    			['Third age robe top'] = { droprate=1/132, group=1360, label='broadcast' },
    			['Third age robe'] = { droprate=1/132, group=1361, label='broadcast' },
    			['Third age mage hat'] = { droprate=1/132, group=1362, label='broadcast' },
    			['Third age amulet'] = { droprate=1/132, group=1363, label='broadcast' },
    			['Third age platelegs'] = { droprate=1/132, group=1370, label='broadcast' },
    			['Third age platebody'] = { droprate=1/132, group=1371, label='broadcast' },
    			['Third age full helmet'] = { droprate=1/132, group=1372, label='broadcast' },
    			['Third age kiteshield'] = { droprate=1/132, group=1373, label='broadcast' },
}

-- Note: the probability for reaching the top-level rare rewards table has been factored out.
local eliteDrops = {
    			['Robin Hood tunic'] = { droprate=1/2, group=1000 },
    			['Robin Hood tights'] = { droprate=1/2, group=1001 },
    			['Dragon staff'] = { droprate=1, group=1010 },
    			['Penguin staff'] = { droprate=1, group=1011 },
    			['Bat staff'] = { droprate=1, group=1012 },
    			['Wolf staff'] = { droprate=1, group=1013 },
    			['Cat staff'] = { droprate=1, group=1014 },
    			-- 69/70 * 1/2 = 69/140
    			['Dragon cane'] = { droprate=69/140, group=1020 },
    			['Fury ornament kit'] = { droprate=1, group=1030 },
    			['Dragon full helm ornament kit (or)'] = { droprate=1, group=1031 },
				['Dragon platelegs/skirt ornament kit (or)'] = { droprate=1, group=1032 },
    			['Dragon platebody ornament kit (or)'] = { droprate=1, group=1033 },
    			['Dragon sq shield ornament kit (or)'] = { droprate=1, group=1034 },
    			['Dragon full helm ornament kit (sp)'] = { droprate=1, group=1035 },
				['Dragon platelegs/skirt ornament kit (sp)'] = { droprate=1, group=1036 },
    			['Dragon platebody ornament kit (sp)'] = { droprate=1, group=1037 },
    			['Dragon sq shield ornament kit (sp)'] = { droprate=1, group=1038 },
    			['Armadyl crozier'] = { droprate=1, group=1040 },
    			['Bandos crozier'] = { droprate=1, group=1041 },
    			['Ancient crozier'] = { droprate=1, group=1042 },
    			['Armadyl stole'] = { droprate=1, group=1050 },
    			['Bandos stole'] = { droprate=1, group=1051 },
    			['Ancient stole'] = { droprate=1, group=1052 },
    			['Rune platebody (Ancient)'] = { droprate=1, group=1060 },
    			['Rune platelegs (Ancient)'] = { droprate=1, group=1061 },
    			['Rune plateskirt (Ancient)'] = { droprate=1, group=1062 },
    			['Rune full helm (Ancient)'] = { droprate=1, group=1063 },
    			['Rune kiteshield (Ancient)'] = { droprate=1, group=1064 },
    			['Rune platebody (Armadyl)'] = { droprate=1, group=1070 },
    			['Rune platelegs (Armadyl)'] = { droprate=1, group=1071 },
    			['Rune plateskirt (Armadyl)'] = { droprate=1, group=1072 },
    			['Rune full helm (Armadyl)'] = { droprate=1, group=1073 },
    			['Rune kiteshield (Armadyl)'] = { droprate=1, group=1074 },
    			['Rune platebody (Bandos)'] = { droprate=1, group=1080 },
    			['Rune platelegs (Bandos)'] = { droprate=1, group=1081 },
    			['Rune plateskirt (Bandos)'] = { droprate=1, group=1082 },
    			['Rune full helm (Bandos)'] = { droprate=1, group=1083 },
    			['Rune kiteshield (Bandos)'] = { droprate=1, group=1084 },
    			['Blessed dragonhide vambraces (Zaros)'] = { droprate=1, group=1090 },
    			['Blessed dragonhide body (Zaros)'] = { droprate=1, group=1091 },
    			['Blessed dragonhide chaps (Zaros)'] = { droprate=1, group=1092 },
    			['Blessed dragonhide coif (Zaros)'] = { droprate=1, group=1093 },
    			['Blessed dragonhide vambraces (Bandos)'] = { droprate=1, group=1090 },
    			['Blessed dragonhide body (Bandos)'] = { droprate=1, group=1091 },
    			['Blessed dragonhide chaps (Bandos)'] = { droprate=1, group=1092 },
    			['Blessed dragonhide coif (Bandos)'] = { droprate=1, group=1093 },
    			['Blessed dragonhide vambraces (Armadyl)'] = { droprate=1, group=1100 },
    			['Blessed dragonhide body (Armadyl)'] = { droprate=1, group=1101 },
    			['Blessed dragonhide chaps (Armadyl)'] = { droprate=1, group=1102 },
    			['Blessed dragonhide coif (Armadyl)'] = { droprate=1, group=1103 },
    			['Black dragon mask'] = { droprate=1/6, group=1110 },
    			['Frost dragon mask'] = { droprate=1/6, group=1111 },
    			['Bronze dragon mask'] = { droprate=1/6, group=1112 },
    			['Iron dragon mask'] = { droprate=1/6, group=1113 },
    			['Steel dragon mask'] = { droprate=1/6, group=1114 },
    			['Mithril dragon mask'] = { droprate=1/6, group=1115 },
    			-- There is an inconsistency on [[Treasure Trails/Rewards]] for the Sack of effigies drop rate. From the nested drop table algorithm listed on that page, this should be 5 * 1/14 * 1/54 * 69/70 * 1/40 = 1/6135.
    			-- The actual drop rate listed on that page is 1/5908.
    			-- For clarity, this calculator assumes the nested drop table slots are accurate. This is also consistent with with Backstab cape drop rate, which uses the same nested drop table slots.
    			-- 69/70 * 1/40 = 69/2800
    			['Sack of effigies'] = { droprate=69/2800, group=1120, label='broadcast' },
    			-- 69/70 * 39/40 * 1/20 = 2691 / 56000
    			['Backstab cape'] = { droprate=2691/56000, group=1130, label='broadcast' },
    			['Shadow dye'] = { droprate=1/21, group=1140, label='broadcast' },
    			-- There is also an inconsistency on [[Treasure Trails/Rewards]] for the barrows dye drop rate. From the nested drop table algorithm listed on that page, this should be 5 * 1/14 * 1/54 * 21/22 * 15/16 * 1/12 = 1/2028.
    			-- The actual drop rate on that page is 1/1,859, which is equal to the last drop table having 11 entries, not 12. For clarity, this calculator assumes there are 12 entries on the barrows dye table.
    			-- 20/21 * 15/16 * 1/12 = 25/336
    			['Barrows dye'] = { droprate=25/336, group=1150, label='broadcast' },
    			-- 20/21 * 1/16 = 5/84
    			['Ice dye'] = { droprate=5/84, group=1160, label='broadcast' },
    			['Third Age dye'] = { droprate=1/70, group=1170, label='broadcast' },
    			['Blood dye'] = { droprate=1/70, group=1180, label='broadcast' },
    			-- There is also an inconsistency for the third age druidic drop table on [[Treasure Trails/Rewards]]. The nested drop table algorithm gives the per-item chance as 5 * 1/14 * 1/54 * 1/51 * 1/5 = 1/38556.
    			-- The actual drop rate listed on that page is 1/38314, which corresponds to the last drop table having 50.6 entries (or potentially a more complex nesting), not 51.
    			-- For clarity, this calculator assumes there are 51 entries on the third age druidic table. This is also consistent with the God bow drop rates.
    			-- 1/51 * 1/5 = 1/255
    			['Third age druidic staff'] = { droprate=1/255, group=1190, label='broadcast' },
    			['Third age druidic cloak'] = { droprate=1/255, group=1191, label='broadcast' },
    			['Third age druidic wreath'] = { droprate=1/255, group=1192, label='broadcast' },
    			['Third age druidic robe top'] = { droprate=1/255, group=1193, label='broadcast' },
    			['Third age druidic robe bottom'] = { droprate=1/255, group=1194, label='broadcast' },
    			-- 50/51 * 1/3 = 50/153
    			['Guthix bow'] = { droprate=50/153, group=1200 },
    			['Zamorak bow'] = { droprate=50/153, group=1200 },
    			['Saradomin bow'] = { droprate=50/153, group=1200 },
}

local masterDrops = {
    			['Flaming sword enchantment'] = { droprate=1, group=1000 },
    			['Elemental impetus'] = { droprate=1/2, group=1010 },
    			['Golden thread'] = { droprate=1/2, group=1011 },
    			-- Box of clue scrolls is quite unusual, in that it appears to be a shared table roll. This means it implicitly occurs (13/14)^6 * (1/6) as often as others, and then appears to occur ~1/100 on shared.
    			-- (13/14)^6 * (1/6) * (1/100) * 14 * 42 = 0.62829
    			['Box of clue scrolls'] = { droprate=0.62829, group=1020 },
    			['Hobby unicorn (white)'] = { droprate=1, group=1030 },
    			['Hobby unicorn (black)'] = { droprate=1, group=1031 },
    			['Pyjama top'] = { droprate=1, group=1040 },
    			['Pyjama bottoms'] = { droprate=1, group=1041 },
    			['Pyjama slippers'] = { droprate=1, group=1042 },
    			['Heavy chest'] = { droprate=1, group=1050 },
    			['Bag of clues'] = { droprate=1, group=1060 },
    			['Ring of coins'] = { droprate=1, group=1070 },
    			['Ring of trees'] = { droprate=1, group=1071 },
    			['Round glasses (black)'] = { droprate=1/3, group=1080 },
    			['Round glasses (blue)'] = { droprate=1/3, group=1081 },
    			['Round glasses (green)'] = { droprate=1/3, group=1082 },
    			['Stylish glasses (black)'] = { droprate=1/3, group=1090 },
    			['Stylish glasses (blue)'] = { droprate=1/3, group=1091 },
    			['Stylish glasses (green)'] = { droprate=1/3, group=1092 },
    			['Half-moon spectacles (black)'] = { droprate=1/3, group=1100 },
    			['Half-moon spectacles (blue)'] = { droprate=1/3, group=1101 },
    			['Half-moon spectacles (green)'] = { droprate=1/3, group=1102 },
    			['Adamant dragon mask'] = { droprate=1, group=1110 },
    			['Rune dragon mask'] = { droprate=1, group=1111 },
    			['Dragonstone dragon mask'] = { droprate=1, group=1112 },
    			['Onyx dragon mask'] = { droprate=1, group=1113 },
    			['Hydrix dragon mask'] = { droprate=1, group=1114 },
    			['Gilded boater'] = { droprate=1, group=1120 },
    			['Gilded cavalier'] = { droprate=1, group=1121 },
    			['Samurai kasa'] = { droprate=1, group=1122 },
    			['Reaper ornament kit'] = { droprate=1, group=1130 },
    			['Soul ornament kit'] = { droprate=1, group=1131 },
    			['Tuxedo jacket'] = { droprate=1, group=1140 },
    			['Tuxedo trousers'] = { droprate=1, group=1141 },
    			['Tuxedo shoes'] = { droprate=1, group=1142 },
    			['Tuxedo gloves'] = { droprate=1, group=1143 },
    			['Tuxedo cravat'] = { droprate=1, group=1144 },
    			['Evening bolero'] = { droprate=1, group=1150 },
    			['Evening dipped skirt'] = { droprate=1, group=1151 },
    			['Evening shoes'] = { droprate=1, group=1152 },
    			['Evening gloves'] = { droprate=1, group=1153 },
    			['Evening masquerade mask'] = { droprate=1, group=1154 },
    			['Heated tea flask'] = { droprate=1, group=1160 },
    			['Elemental battlestaff'] = { droprate=179/180, group=1170 },
    			['Pack yak mask'] = { droprate=1, group=1180 },
    			-- 84/85 * 1/60 = 7/425
    			['Sack of effigies'] = { droprate=7/425, group=1190, label='broadcast' },
    			-- 84/85 * 59/60 * 1/30 = 413/12750
    			['Backstab cape'] = { droprate=413/12750, group=1200, label='broadcast' },
    			['Shadow dye'] = { droprate=1/28, group=1210, label='broadcast' },
    			-- 27/28 * 18/19 * 1/14 = 243/3724
    			['Barrows dye'] = { droprate=243/3724, group=1220, label='broadcast' },
    			-- 27/28 * 1/19 = 27/532
    			['Ice dye'] = { droprate=27/532, group=1230, label='broadcast' },
    			['Third Age dye'] = { droprate=1/85, group=1240, label='broadcast' },
    			['Blood dye'] = { droprate=1/90, group=1250, label='broadcast' },
    			-- Weapons are 1/300. Others are 1/300 * 1/3 = 1/900
    			['Second-Age full helm'] = { droprate=1/900, group=1260, label='broadcast' },
    			['Second-Age platebody'] = { droprate=1/900, group=1261, label='broadcast' },
    			['Second-Age platelegs'] = { droprate=1/900, group=1262, label='broadcast' },
    			['Second-Age sword'] = { droprate=1/300, group=1270, label='broadcast' },
    			['Second-Age mage mask'] = { droprate=1/900, group=1280, label='broadcast' },
    			['Second-Age robe top'] = { droprate=1/900, group=1281, label='broadcast' },
    			['Second-Age robe bottom'] = { droprate=1/900, group=1282, label='broadcast' },
    			['Second-Age staff'] = { droprate=1/300, group=1290, label='broadcast' },
    			['Second-Age range coif'] = { droprate=1/900, group=1300, label='broadcast' },
    			['Second-Age range top'] = { droprate=1/900, group=1301, label='broadcast' },
    			['Second-Age range legs'] = { droprate=1/900, group=1302, label='broadcast' },
    			['Second-Age bow'] = { droprate=1/300, group=1310, label='broadcast' },
    			["Orlando Smith's hat"] = { droprate=1/180, group=1320, label='broadcast' },
}

return {
    ['config template'] = {
        module = 'Collection log calculator',
        modulefunc = 'calc',
        form = 'ClueCollectionLogForm',
        result = 'ClueCollectionLogResult',
        outputtype = 'basic',

        param1 = 'type',
        type1 = 'hidden',
        default1 = 'Clue',

        param2 = 'colName',
        label2 = 'Collection log',
        type2 = 'select',
        range2 = {},
        toggles2 = {},
    },
    collectionData = {
    	['Hard'] = {
    		drops = hardDrops,
    		params = {
                ['Golden title variant'] = {
                    type = 'check',
                    default = 'false',
                    order = 1
                },
                ['selection group'] = {
                	type = 'group',
                	label = 'Groups to select',
                	range = "Show common log items?,Show gilded items?,Show broadcast items?",
                	order = 2
                },
                ['Show common log items?'] = {
                	type = 'check',
                	toggles = 'common group',
                	help = 'If unchecked it is assumed you already have all common drops (i.e. not a broadcast or gilded)',
                	order = 5
                },
                ['Show gilded items?'] = {
                	type = 'check',
                	toggles = 'gilded group',
                	help = 'If unchecked it is assumed you already have all gilded items',
                	order = 4
                },
                ['Show broadcast items?'] = {
                	type = 'check',
                	default = 'true',
                	toggles = 'true=broadcast group',
                	help = 'If unchecked, it is assumed you already have all rare items that result in a world broadcast.',
                	order = 3
                },
                ['common group'] = {
                	type = 'group',
                	label = 'Common log items',
                	range = findLabeledDrops(hardDrops, nil),
                	order = 8
                },
            	['gilded group'] = {
                	type = 'group',
                	label = 'Gilded armour',
                	range = findLabeledDrops(hardDrops, 'gilded'),
                	order = 7
                },
                ['broadcast group'] = {
                	type = 'group',
                	label = 'Broadcast log items',
                	range = findLabeledDrops(hardDrops, 'broadcast'),
                	help = 'Rare log collection items that result in a world broadcast',
                	order = 6
                },
            },
            note = 'Accounts for T4 luck, bad luck mitigation, "pity" rolls, and re-rolls every 3 caskets',
    		handler = 'hard',
    		genRange = 500000
    	},
		['Elite'] = {
    		drops = eliteDrops,
    		params = {
                ['Golden title variant'] = {
                    type = 'check',
                    default = 'false',
                    order = 1
                },
                ['selection group'] = {
                	type = 'group',
                	label = 'Groups to select',
                	range = "Show common log items?,Show broadcast items?",
                	order = 2
                },
                ['Show common log items?'] = {
                	type = 'check',
                	toggles = 'common group',
                	help = 'If unchecked it is assumed you already have all common drops (i.e. not a broadcast)',
                	order = 4
                },
                ['Show broadcast items?'] = {
                	type = 'check',
                	default = 'true',
                	toggles = 'true=broadcast group',
                	help = 'If unchecked, it is assumed you already have all rare items that result in a world broadcast.',
                	order = 3
                },
                ['common group'] = {
                	type = 'group',
                	label = 'Common log items',
                	range = findLabeledDrops(eliteDrops, nil),
                	order = 6
                },
                ['broadcast group'] = {
                	type = 'group',
                	label = 'Broadcast log items',
                	range = findLabeledDrops(eliteDrops, 'broadcast'),
                	help = 'Rare log collection items that result in a world broadcast',
                	order = 5
                },
            },
            note = 'Accounts for T4 luck, bad luck mitigation, "pity" rolls, and re-rolls (both ones gained every 3 caskets, and ones obtained as tokens)',
    		handler = 'elite',
    		genRange = 500000
    	},
		['Master'] = {
    		drops = masterDrops,
    		params = {
                ['Collection type'] = {
                    type = 'select',
                    range = 'Base title,Golden title,Full log',
                    default = 'Base title',
                    order = 1
                },
                ['selection group'] = {
                	type = 'group',
                	label = 'Groups to select',
                	range = "Show common log items?,Show broadcast items?",
                	order = 2
                },
                ['Show common log items?'] = {
                	type = 'check',
                	toggles = 'common group',
                	help = 'If unchecked it is assumed you already have all common drops (i.e. not a broadcast or gilded)',
                	order = 4
                },
                ['Show broadcast items?'] = {
                	type = 'check',
                	default = 'true',
                	toggles = 'true=broadcast group',
                	help = 'If unchecked, it is assumed you already have all rare items that result in a world broadcast.',
                	order = 3
                },
                ['common group'] = {
                	type = 'group',
                	label = 'Common log items',
                	range = findLabeledDrops(masterDrops, nil),
                	order = 6
                },
                ['broadcast group'] = {
                	type = 'group',
                	label = 'Broadcast log items',
                	range = findLabeledDrops(masterDrops, 'broadcast'),
                	help = 'Rare log collection items that result in a world or global broadcast',
                	order = 5
                },
            },
            note = 'Accounts for T4 luck, bad luck mitigation, and re-rolls (both ones gained every 3 caskets, and ones obtained as tokens)',
    		handler = 'master',
    		genRange = 500000
    	},

    }
}
-- </nowiki>