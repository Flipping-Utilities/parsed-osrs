return {
	-- Crew
	crew1 = {
			num = 7,
			names = {"Varrock Chef","Brimhaven Pirate","Catherby Fisherman","Ardougne Shopkeeper","Bamboo Golem","First Mate","Cyclops"},
			links = {false,false,false,false,false,"First Mate (player-owned port)","Cyclops (player-owned port)"},
			morale = {300,0,0,100,120,100,200},
			combat = {0,300,0,0,200,100,300},
			seafaring = {0,0,300,0,0,100,0},
			traits = {false,false,false,'M',false,'S',false},
			traitValues = {false,false,false,1.1,false,25,false}
		},
	crew2 = {
			num = 6,
			names = {"Eastern Bannerman","Eastern Musketeer","Eastern Guide","Exploding Golem","Eastern Overseer","Siren Whalerider"},
			links = {false,false,false,false,false,false},
			morale = {700,0,0,340,240,0},
			combat = {0,700,0,400,240,400},
			seafaring = {0,0,700,0,240,700},
			traits = {false,false,false,false,'S',false},
			traitValues = {false,false,false,false,50,false}
		},
	crew3 = {
			num = 6,
			names = {"Blazing Lantern Clansman","Golden Katana Clansman","Storm Riders Clansman","Trader","Slate Golem","Feral Chimera"},
			links = {false,false,false,"Trader (player-owned-port)",false,false},
			morale = {1000,0,0,300,500,700},
			combat = {0,1000,0,0,600,1000},
			seafaring = {0,0,1000,0,0,0},
			traits = {false,false,false,'M',false,false},
			traitValues = {false,false,false,1.2,false,false}
		},
	crew4 = {
			num = 7,
			names = {"Card Sharp","Crows' Nest Sniper","Cartographer","Merchant","Cherrywood Golem","Bureaucrat","Sea Witch"},
			links = {false,false,false,"Merchant (player-owned-port)",false,false,false},
			morale = {1500,0,0,500,600,500,700},
			combat = {0,1500,0,0,1000,500,0},
			seafaring = {0,0,1500,0,0,500,1500},
			traits = {false,false,false,'M',false,'S',false},
			traitValues = {false,false,false,1.25,false,75,false}
		},
	crew5 = {
			num = 6,
			names = {"Farcrier","Bounty Hunter","Sea Dog","Jade Merchant","Jade Golem","Judge of Dice"},
			links = {false,"Bounty Hunter (player-owned port)",false,false,false,false},
			morale = {2000,0,0,600,800,900},
			combat = {0,2000,0,0,1300,900},
			seafaring = {0,0,2000,0,0,900},
			traits = {false,false,false,'M',false,'S'},
			traitValues = {false,false,false,1.3,false,100}
		},
	crew6 = {
			num = 4,
			names = {"Travelling Band","Ferocious Tiger-Rider","Harem of Fortune Tellers","Oxhead and Horseface"},
			links = {false,false,false,false},
			morale = {2400,0,0,1000},
			combat = {0,2400,0,1000},
			seafaring = {0,0,2400,1000},
			traits = {false,false,false,false},
			traitValues = {false,false,false,false}
		},
	crew7 = {
			num = 6,
			names = {"Party Animal","Sea-fort Guard","Pearl Diver","Reef Rider","Terracotta Merchant","Wisp"},
			links = {false,false,false,false,false,"Wisp (player-owned port)"},
			morale = {3000,0,0,900,1300,600},
			combat = {0,3000,0,900,0,1500},
			seafaring = {0,0,3000,900,0,1500},
			traits = {false,false,false,false,'M',false},
			traitValues = {false,false,false,false,1.33,false}
		},
	crew8 = {
			num = 5,
			names = {"Zhonghu Player","Gu Bodyguard","Stargazer","Azure Golem","Kharidian Exile"},
			links = {false,false,false,false,false},
			morale = {4200,0,0,1800,900},
			combat = {0,4200,0,2200,900},
			seafaring = {0,0,4200,0,2900},
			traits = {false,false,false,false,'S'},
			traitValues = {false,false,false,false,125}
		},
	
	-- Rams
	ram1 = {
			names = {"Polished Figurehead","Sturdy Ram"},
			morale = {100,0},
			combat = {0,100},
			seafaring = {0,0}
		},
	ram2 = {
			names = {"Enchanted Figurehead","Reinforced Ram"},
			morale = {200,0},
			combat = {0,200},
			seafaring = {0,0}
		},
	ram3 = {
			names = {"Skeletal Figurehead","Armoured Ram"},
			morale = {350,0},
			combat = {0,350},
			seafaring = {0,0}
		},
	ram4 = {
			names = {"Ghostly Figurehead","Battle Ram"},
			morale = {500,0},
			combat = {0,500},
			seafaring = {0,0}
		},
	ram5 = {
			names = {"Intrepid Figurehead","War Ram"},
			morale = {600,0},
			combat = {0,600},
			seafaring = {0,0}
		},
	ram6 = {
			names = {"Inspiring Figurehead","Spitfire Cannon"},
			morale = {800,0},
			combat = {0,800},
			seafaring = {0,0}
		},
	ram7 = {
			names = {"Spitfire Cannon","Figurehead of the Spires"},
			morale = {0,950},
			combat = {800,0},
			seafaring = {0,100}
		},
	ram8 = {
			names = {"Figurehead of the Spires","Ram of the Bladewing"},
			morale = {950,0},
			combat = {0,1100},
			seafaring = {100,0}
		},
	
	-- Deck items
	deck1 = {
            names = {"Sturdy Rigging","Large Crate of Food","Single Cannon"},
            morale = {0,200,0},
            combat = {0,0,200},
            seafaring = {200,0,0}
        },
    deck2 = {
            names = {"Entwined Rigging","Small Crate of Riches","Cannon x2"},
            morale = {0,450,0},
            combat = {0,0,450},
            seafaring = {450,0,0}
        },
    deck3 = {
            names = {"Oxskin Rigging","Large Crate of Riches","Heavy Cannon x2"},
            morale = {0,700,0},
            combat = {0,0,700},
            seafaring = {700,0,0}
        },
    deck4 = {
            names = {"Ornate Rigging","Eastern Artefacts","Cannon x3"},
            morale = {0,1000,0},
            combat = {0,0,1000},
            seafaring = {1000,0,0}
        },
    deck5 = {
            names = {"Whaleskin Rigging","Eastern Treasures","Cannon x4"},
            morale = {0,1200,0},
            combat = {0,0,1200},
            seafaring = {1200,0,0}
        },
    deck6 = {
            names = {"Dragonskin Rigging","Eastern Relics","Heavy Cannon x4"},
            morale = {0,1350,0},
            combat = {0,0,1350},
            seafaring = {1350,0,0}
        },
    deck7 = {
            names = {"Dragonskin Rigging","Eastern Relics","Overwhelmingly Large Cannon x4"},
            morale = {0,1350,0},
            combat = {0,0,1750},
            seafaring = {1350,0,0}
        },
    deck8 = {
            names = {"Overwhelmingly Large Cannon x4","Bladewing Rigging","Fineglow Lanterns"},
            morale = {0,0,2000},
            combat = {1750,0,0},
            seafaring = {0,2000,0}
        }
}