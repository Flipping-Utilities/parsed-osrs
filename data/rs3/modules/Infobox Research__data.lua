-- <nowiki>
local p = {}

-- enum 14091
p.exp = {
    --1
    500, 538, 576, 615, 653,
    --6
    692, 730, 769, 807, 846,
    --11
    884, 923, 961, 1000, 1038,
    --16
    1076, 1115, 1153, 1192, 1230,
    --21
    1269, 1307, 1346, 1384, 1423,
    --26
    1461, 1500, 1538, 1576, 1615,
    --31
    1653, 1692, 1730, 1769, 1807,
    --36
    1846, 1884, 1923, 1961, 2000,
    --41
    2150, 2300, 2450, 2600, 2750,
    --46
    2900, 3050, 3200, 3350, 3500,
    --51
    3650, 3800, 3950, 4100, 4250,
    --56
    4400, 4550, 4700, 4850, 5000,
    --61
    5500, 6000, 6500, 7000, 7500,
    --66
    8000, 8500, 9000, 9500, 10000,
    --71
    10500, 11000, 11500, 12000, 12500,
    --76
    13000, 13500, 14000, 14500, 15000,
    --81
    15833, 16666, 17500, 18333, 19166,
    --86
    20000, 20833, 21666, 22500, 23333,
    --91
    24166, 25000, 26785, 28571, 30357,
    --96
    32142, 33928, 35714, 37500, 40000,
    --101
    42500, 45000, 47500, 50000, 52500,
    --106
    55000, 57857, 60714, 63571, 66428,
    --111
    69285, 72142, 75000, 78571, 82142,
    --116
    85714, 89285, 92857, 96428, 100000,
}

p.type = {
    ["general"] = { 1, "General", 0.01 },
    ["special"] = { 2, "Special", 0.1 },
};

p.digsite = {
    ["kharid-et"] = {
        2802,
        "Kharid-et", "Kharid-et Dig Site",
        "Archaeology - Kharid-et achievement icon.png", "Kharid-et research background.png"
    },
    ["everlight"] = {
        2803,
        "Everlight", "Everlight Dig Site",
        "Archaeology - Everlight achievement icon.png", "Everlight research background.png"
    },
    ["infernal source"] = {
        2804,
        "Infernal Source", "Infernal Source Dig Site",
        "Archaeology - Infernal Source achievement icon.png", "Infernal Source research background.png"
    },
    ["stormguard citadel"] = {
        2805,
        "Stormguard Citadel", "Stormguard Citadel Dig Site",
        "Archaeology - Stormguard achievement icon.png", "Stormguard Citadel research background.png"
    },
    ["warforge"] = {
        2806,
        "Warforge", "Warforge Dig Site",
        "Archaeology - Warforge achievement icon.png", "Warforge research background.png"
    },
    ["orthen"] = {
        3703,
        "Orthen", "Orthen Dig Site",
        "Archaeology - Orthen achievement icon.png", "Orthen research background.png"
    },
    ["senntisten"] = {
        4408,
        "Senntisten", "Senntisten Dig Site",
        "Archaeology - Senntisten achievement icon.png", "Senntisten research background.png"
    },
    ["daemonheim"] = {
    	13665,
    	"Daemonheim", "Daemonheim Dig Site",
    	"Archaeology - Daemonheim achievement icon.png", "Daemonheim research background.png"
    },
    ["moonrise"] = {
    	13665,
    	"Moonrise", "Moonrise Dig Site",
    	"Archaeology - Moonrise achievement icon.png", "Moonrise research background.png"
    },
    ["none"] = {
        nil,
        "Archaeology Guild", "Archaeology Guild",
        "Qualification icon.png", "Archaeology Guild research background.png"
    },
};

return p
-- </nowiki>