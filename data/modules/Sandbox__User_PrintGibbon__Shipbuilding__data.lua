local p = {}

p.components = {
    hull = {
        raft = {
            wooden = {
                materials = {
                    ["Logs"] = 10,
                    ["Rope"] = 6,
                    ["Swamp tar"] = 10,
                },
            },
            oak = {
                materials = {
                    ["Oak logs"] = 10,
                    ["Rope"] = 6,
                    ["Swamp tar"] = 10,
                },
            },
            teak = {
                materials = {
                    ["Teak logs"] = 10,
                    ["Rope"] = 6,
                    ["Swamp tar"] = 10,
                    ["Lead bar"] = 5,
                },
            },
            mahogany = {
                materials = {
                    ["Mahogany logs"] = 10,
                    ["Rope"] = 6,
                    ["Swamp tar"] = 10,
                    ["Lead bar"] = 5,
                },
            },
            camphor = {
                materials = {
                    ["Camphor logs"] = 10,
                    ["Rope"] = 6,
                    ["Swamp tar"] = 10,
                    ["Lead bar"] = 5,
                },
            },
            ironwood = {
                materials = {
                    ["Ironwood logs"] = 10,
                    ["Rope"] = 6,
                    ["Swamp tar"] = 10,
                    ["Cupronickel bar"] = 5,
                },
            },
            rosewood = {
                materials = {
                    ["Rosewood logs"] = 10,
                    ["Rope"] = 6,
                    ["Swamp tar"] = 10,
                    ["Cupronickel bar"] = 5,
                },
            },
        },

        skiff = {
            wooden = {
                materials = {
                    ["Wooden hull parts"] = 10,
                    ["Bronze nails"] = 300,
                    ["Swamp tar"] = 20,
                },
            },
            oak = {
                materials = {
                    ["Oak hull parts"] = 10,
                    ["Iron nails"] = 300,
                    ["Swamp tar"] = 20,
                },
            },
            teak = {
                materials = {
                    ["Teak hull parts"] = 10,
                    ["Steel nails"] = 300,
                    ["Swamp tar"] = 20,
                    ["Lead bar"] = 5,
                },
            },
            mahogany = {
                materials = {
                    ["Mahogany hull parts"] = 10,
                    ["Mithril nails"] = 300,
                    ["Swamp tar"] = 20,
                    ["Lead bar"] = 5,
                },
            },
            camphor = {
                materials = {
                    ["Camphor hull parts"] = 10,
                    ["Adamantite nails"] = 300,
                    ["Swamp tar"] = 20,
                    ["Lead bar"] = 5,
                },
            },
            ironwood = {
                materials = {
                    ["Ironwood hull parts"] = 10,
                    ["Rune nails"] = 300,
                    ["Swamp tar"] = 20,
                    ["Cupronickel bar"] = 5,
                },
            },
            rosewood = {
                materials = {
                    ["Rosewood hull parts"] = 10,
                    ["Dragon nails"] = 300,
                    ["Swamp tar"] = 20,
                    ["Cupronickel bar"] = 5,
                },
            },
        },

        sloop = {
            wooden = {
                materials = {
                    ["Large wooden hull parts"] = 16,
                    ["Bronze nails"] = 600,
                    ["Swamp tar"] = 25,
                },
            },
            oak = {
                materials = {
                    ["Large oak hull parts"] = 16,
                    ["Iron nails"] = 600,
                    ["Swamp tar"] = 25,
                },
            },
            teak = {
                materials = {
                    ["Large teak hull parts"] = 16,
                    ["Steel nails"] = 600,
                    ["Swamp tar"] = 25,
                    ["Lead bar"] = 5,
                },
            },
            mahogany = {
                materials = {
                    ["Large mahogany hull parts"] = 16,
                    ["Mithril nails"] = 600,
                    ["Swamp tar"] = 25,
                    ["Lead bar"] = 5,
                },
            },
            camphor = {
                materials = {
                    ["Large camphor hull parts"] = 16,
                    ["Adamantite nails"] = 600,
                    ["Swamp tar"] = 25,
                    ["Lead bar"] = 5,
                },
            },
            ironwood = {
                materials = {
                    ["Large ironwood hull parts"] = 16,
                    ["Rune nails"] = 600,
                    ["Swamp tar"] = 25,
                    ["Cupronickel bar"] = 5,
                },
            },
            rosewood = {
                materials = {
                    ["Large rosewood hull parts"] = 16,
                    ["Dragon nails"] = 600,
                    ["Swamp tar"] = 25,
                    ["Cupronickel bar"] = 5,
                },
            },
        },
    },
	helm = {
	    raft = {
	        bronze = {
	            materials = {
	                ["Plank"] = 2,
	                ["Bronze bar"] = 4,
	            },
	        },
	        iron = {
	            materials = {
	                ["Oak plank"] = 2,
	                ["Iron bar"] = 4,
	            },
	        },
	        steel = {
	            materials = {
	                ["Teak plank"] = 2,
	                ["Steel bar"] = 4,
	            },
	        },
	        mithril = {
	            materials = {
	                ["Mahogany plank"] = 2,
	                ["Mithril bar"] = 4,
	            },
	        },
	        adamant = {
	            materials = {
	                ["Camphor plank"] = 2,
	                ["Adamantite bar"] = 4,
	            },
	        },
	        rune = {
	            materials = {
	                ["Ironwood plank"] = 2,
	                ["Runite bar"] = 4,
	            },
	        },
	        dragon = {
	            materials = {
	                ["Rosewood plank"] = 2,
	                ["Dragon metal sheet"] = 4,
	            },
	        },
	    },
	
	    skiff = {
	        bronze = {
	            materials = {
	                ["Plank"] = 3,
	                ["Bronze bar"] = 6,
	            },
	        },
	        iron = {
	            materials = {
	                ["Oak plank"] = 3,
	                ["Iron bar"] = 6,
	            },
	        },
	        steel = {
	            materials = {
	                ["Teak plank"] = 3,
	                ["Steel bar"] = 6,
	            },
	        },
	        mithril = {
	            materials = {
	                ["Mahogany plank"] = 3,
	                ["Mithril bar"] = 6,
	            },
	        },
	        adamant = {
	            materials = {
	                ["Camphor plank"] = 3,
	                ["Adamantite bar"] = 6,
	            },
	        },
	        rune = {
	            materials = {
	                ["Ironwood plank"] = 3,
	                ["Runite bar"] = 6,
	            },
	        },
	        dragon = {
	            materials = {
	                ["Rosewood plank"] = 3,
	                ["Dragon metal sheet"] = 6,
	            },
	        },
	    },
	
	    sloop = {
	        bronze = {
	            materials = {
	                ["Plank"] = 4,
	                ["Bronze bar"] = 8,
	            },
	        },
	        iron = {
	            materials = {
	                ["Oak plank"] = 4,
	                ["Iron bar"] = 8,
	            },
	        },
	        steel = {
	            materials = {
	                ["Teak plank"] = 4,
	                ["Steel bar"] = 8,
	            },
	        },
	        mithril = {
	            materials = {
	                ["Mahogany plank"] = 4,
	                ["Mithril bar"] = 8,
	            },
	        },
	        adamant = {
	            materials = {
	                ["Camphor plank"] = 4,
	                ["Adamantite bar"] = 8,
	            },
	        },
	        rune = {
	            materials = {
	                ["Ironwood plank"] = 4,
	                ["Runite bar"] = 8,
	            },
	        },
	        dragon = {
	            materials = {
	                ["Rosewood plank"] = 4,
	                ["Dragon metal sheet"] = 8,
	            },
	        },
	    },
	},
	
	mast = {
	    raft = {
	        wooden = {
	            materials = {
	                ["Logs"] = 5,
	                ["Bronze nails"] = 20,
	                ["Bolt of linen"] = 5,
	            },
	        },
	        oak = {
	            materials = {
	                ["Oak logs"] = 5,
	                ["Iron nails"] = 20,
	                ["Bolt of linen"] = 5,
	            },
	        },
	        teak = {
	            materials = {
	                ["Teak logs"] = 5,
	                ["Steel nails"] = 20,
	                ["Bolt of canvas"] = 5,
	            },
	        },
	        mahogany = {
	            materials = {
	                ["Mahogany logs"] = 5,
	                ["Mithril nails"] = 20,
	                ["Bolt of canvas"] = 5,
	            },
	        },
	        camphor = {
	            materials = {
	                ["Camphor logs"] = 5,
	                ["Adamantite nails"] = 20,
	                ["Bolt of canvas"] = 5,
	            },
	        },
	        ironwood = {
	            materials = {
	                ["Ironwood logs"] = 5,
	                ["Rune nails"] = 20,
	                ["Bolt of cotton"] = 5,
	            },
	        },
	        rosewood = {
	            materials = {
	                ["Rosewood logs"] = 5,
	                ["Dragon nails"] = 20,
	                ["Bolt of cotton"] = 5,
	            },
	        },
	    },
	
	    skiff = {
	        wooden = {
	            materials = {
	                ["Logs"] = 10,
	                ["Bronze nails"] = 40,
	                ["Bolt of linen"] = 5,
	            },
	        },
	        oak = {
	            materials = {
	                ["Oak logs"] = 10,
	                ["Iron nails"] = 40,
	                ["Bolt of linen"] = 5,
	            },
	        },
	        teak = {
	            materials = {
	                ["Teak logs"] = 10,
	                ["Steel nails"] = 40,
	                ["Bolt of canvas"] = 5,
	            },
	        },
	        mahogany = {
	            materials = {
	                ["Mahogany logs"] = 10,
	                ["Mithril nails"] = 40,
	                ["Bolt of canvas"] = 5,
	            },
	        },
	        camphor = {
	            materials = {
	                ["Camphor logs"] = 10,
	                ["Adamantite nails"] = 40,
	                ["Bolt of canvas"] = 5,
	            },
	        },
	        ironwood = {
	            materials = {
	                ["Ironwood logs"] = 10,
	                ["Rune nails"] = 40,
	                ["Bolt of cotton"] = 5,
	            },
	        },
	        rosewood = {
	            materials = {
	                ["Rosewood logs"] = 10,
	                ["Dragon nails"] = 40,
	                ["Bolt of cotton"] = 5,
	            },
	        },
	    },
	
	    sloop = {
	        wooden = {
	            materials = {
	                ["Logs"] = 15,
	                ["Bronze nails"] = 60,
	                ["Bolt of linen"] = 10,
	            },
	        },
	        oak = {
	            materials = {
	                ["Oak logs"] = 15,
	                ["Iron nails"] = 60,
	                ["Bolt of linen"] = 10,
	            },
	        },
	        teak = {
	            materials = {
	                ["Teak logs"] = 15,
	                ["Steel nails"] = 60,
	                ["Bolt of canvas"] = 10,
	            },
	        },
	        mahogany = {
	            materials = {
	                ["Mahogany logs"] = 15,
	                ["Mithril nails"] = 60,
	                ["Bolt of canvas"] = 10,
	            },
	        },
	        camphor = {
	            materials = {
	                ["Camphor logs"] = 15,
	                ["Adamantite nails"] = 60,
	                ["Bolt of canvas"] = 10,
	            },
	        },
	        ironwood = {
	            materials = {
	                ["Ironwood logs"] = 15,
	                ["Rune nails"] = 60,
	                ["Bolt of cotton"] = 10,
	            },
	        },
	        rosewood = {
	            materials = {
	                ["Rosewood logs"] = 15,
	                ["Dragon nails"] = 60,
	                ["Bolt of cotton"] = 10,
	            },
	        },
	    },
	},
	
	keel = {
	    raft = {},
	
	    skiff = {
	        bronze = {
	            materials = {
	                ["Bronze keel parts"] = 10,
	            },
	        },
	        iron = {
	            materials = {
	                ["Iron keel parts"] = 10,
	            },
	        },
	        steel = {
	            materials = {
	                ["Steel keel parts"] = 10,
	                ["Lead bar"] = 5,
	            },
	        },
	        mithril = {
	            materials = {
	                ["Mithril keel parts"] = 10,
	                ["Lead bar"] = 5,
	            },
	        },
	        adamant = {
	            materials = {
	                ["Adamant keel parts"] = 10,
	                ["Lead bar"] = 5,
	            },
	        },
	        rune = {
	            materials = {
	                ["Rune keel parts"] = 10,
	                ["Cupronickel bar"] = 5,
	            },
	        },
	        dragon = {
	            materials = {
	                ["Dragon keel parts"] = 10,
	                ["Cupronickel bar"] = 5,
	            },
	        },
	    },
	
	    sloop = {
	        bronze = {
	            materials = {
	                ["Large bronze keel parts"] = 16,
	            },
	        },
	        iron = {
	            materials = {
	                ["Large iron keel parts"] = 16,
	            },
	        },
	        steel = {
	            materials = {
	                ["Large steel keel parts"] = 16,
	                ["Lead bar"] = 5,
	            },
	        },
	        mithril = {
	            materials = {
	                ["Large mithril keel parts"] = 16,
	                ["Lead bar"] = 5,
	            },
	        },
	        adamant = {
	            materials = {
	                ["Large adamant keel parts"] = 16,
	                ["Lead bar"] = 5,
	            },
	        },
	        rune = {
	            materials = {
	                ["Large rune keel parts"] = 16,
	                ["Cupronickel bar"] = 5,
	            },
	        },
	        dragon = {
	            materials = {
	                ["Large dragon keel parts"] = 16,
	                ["Cupronickel bar"] = 5,
	            },
	        },
	    },
	},
}

p.optionalComponents = {
    eternalbrazier = {
		hasTiers = false,
		materials = {
	        ["Ironwood plank"] = 4,
	        ["Rune nails"] = 16,
	        ["Runite bar"] = 6,
	        ["Cupronickel bar"] = 6,
	        ["Te salt"] = 250,
	        ["Efh salt"] = 250,
	        ["Urt salt"] = 250,
    	},
	},
    inoculationstation = {
		hasTiers = false,
		materials = {
	        ["Teak plank"] = 8,
	        ["Steel nails"] = 32,
	        ["Relicym's balm(4)"] = 6,
	    },
	},
}
p.facilities = {
    cargoHold = {
	    hasTiers = true,
	    tiers = {
	        basic = {
	            materials = {
	                ["Plank"] = 8,
	                ["Bronze nails"] = 32,
	            },
	        },
	
	        oak = {
	            materials = {
	                ["Oak plank"] = 8,
	                ["Iron nails"] = 32,
	            },
	        },
	
	        teak = {
	            materials = {
	                ["Teak plank"] = 8,
	                ["Steel nails"] = 32,
	                ["Lead bar"] = 3,
	            },
	        },
	
	        mahogany = {
	            materials = {
	                ["Mahogany plank"] = 8,
	                ["Mithril nails"] = 32,
	                ["Lead bar"] = 3,
	            },
	        },
	
	        camphor = {
	            materials = {
	                ["Camphor plank"] = 8,
	                ["Adamantite nails"] = 32,
	                ["Lead bar"] = 3,
	            },
	        },
	
	        ironwood = {
	            materials = {
	                ["Ironwood plank"] = 8,
	                ["Rune nails"] = 32,
	                ["Cupronickel bar"] = 3,
	            },
	        },
	
	        rosewood = {
	            materials = {
	                ["Rosewood plank"] = 8,
	                ["Dragon nails"] = 32,
	                ["Cupronickel bar"] = 3,
	            },
	        },
	    },
	},

    cannon = {
		hasTiers = true,
		tiers = {
	        bronze = {
	            materials = {
	                ["Plank"] = 4,
	                ["Bronze nails"] = 16,
	                ["Bronze bar"] = 8,
	            },
	        },
	
	        iron = {
	            materials = {
	                ["Oak plank"] = 4,
	                ["Iron nails"] = 16,
	                ["Iron bar"] = 8,
	            },
	        },
	
	        steel = {
	            materials = {
	                ["Teak plank"] = 4,
	                ["Steel nails"] = 16,
	                ["Steel bar"] = 8,
	            },
	        },
	
	        mithril = {
	            materials = {
	                ["Mahogany plank"] = 4,
	                ["Mithril nails"] = 16,
	                ["Mithril bar"] = 8,
	            },
	        },
	
	        adamant = {
	            materials = {
	                ["Camphor plank"] = 4,
	                ["Adamantite nails"] = 16,
	                ["Adamantite bar"] = 8,
	            },
	        },
	
	        rune = {
	            materials = {
	                ["Ironwood plank"] = 4,
	                ["Rune nails"] = 16,
	                ["Runite bar"] = 8,
	            },
	        },
	
	        dragon = {
	            materials = {
	                ["Rosewood plank"] = 4,
	                ["Dragon nails"] = 16,
	                ["Dragon metal sheet"] = 8,
	                ["Dragon cannon barrel"] = 1,
	            },
	        },
		},
	},
    salvagingHook = {
		hasTiers = true,
		tiers = {
	        bronze = {
	            materials = {
	                ["Plank"] = 4,
	                ["Bronze nails"] = 16,
	                ["Bronze bar"] = 6,
	                ["Rope"] = 1,
	            },
	        },
	
	        iron = {
	            materials = {
	                ["Oak plank"] = 4,
	                ["Iron nails"] = 16,
	                ["Iron bar"] = 6,
	                ["Rope"] = 1,
	            },
	        },
	
	        steel = {
	            materials = {
	                ["Teak plank"] = 4,
	                ["Steel nails"] = 16,
	                ["Steel bar"] = 6,
	                ["Lead bar"] = 3,
	                ["Rope"] = 1,
	            },
	        },
	
	        mithril = {
	            materials = {
	                ["Mahogany plank"] = 4,
	                ["Mithril nails"] = 16,
	                ["Mithril bar"] = 6,
	                ["Lead bar"] = 3,
	                ["Rope"] = 1,
	            },
	        },
	
	        adamant = {
	            materials = {
	                ["Camphor plank"] = 4,
	                ["Adamantite nails"] = 16,
	                ["Adamantite bar"] = 6,
	                ["Lead bar"] = 3,
	                ["Rope"] = 1,
	            },
	        },
	
	        rune = {
	            materials = {
	                ["Ironwood plank"] = 4,
	                ["Rune nails"] = 16,
	                ["Runite bar"] = 6,
	                ["Lead bar"] = 4,
	                ["Cupronickel bar"] = 4,
	                ["Rope"] = 1,
	            },
	        },
	
	        dragon = {
	            materials = {
	                ["Rosewood plank"] = 4,
	                ["Dragon nails"] = 16,
	                ["Dragon metal sheet"] = 6,
	                ["Broken dragon hook"] = 1,
	                ["Cupronickel bar"] = 4,
	                ["Rope"] = 1,
	            },
	        },
	    },
	},
    trawlingNet = {
		hasTiers = true,
	    tiers = {
	        rope = {
	            materials = {
	                ["Rope"] = 7,
	                ["Teak plank"] = 4,
	                ["Steel bar"] = 4,
	                ["Lead bar"] = 2,
	            },
	        },
	
	        linen = {
	            materials = {
	                ["Linen yarn"] = 6,
	                ["Rope"] = 1,
	                ["Mahogany plank"] = 4,
	                ["Mithril bar"] = 4,
	                ["Lead bar"] = 2,
	            },
	        },
	
	        hemp = {
	            materials = {
	                ["Hemp yarn"] = 6,
	                ["Rope"] = 1,
	                ["Camphor plank"] = 4,
	                ["Adamantite bar"] = 4,
	                ["Cupronickel bar"] = 2,
	                ["Ray barbs"] = 4,
	            },
	        },
	
	        cotton = {
	            materials = {
	                ["Cotton yarn"] = 6,
	                ["Rope"] = 1,
	                ["Ironwood plank"] = 4,
	                ["Runite bar"] = 4,
	                ["Cupronickel bar"] = 2,
	                ["Ray barbs"] = 8,
	            },
	        },
	    },
	},
    chumStation = {
		hasTiers = true,
		tiers = {
			basic = {
			    materials = {
			        ["Mahogany plank"] = 10,
			        ["Mithril nails"] = 40,
			        ["Steel bar"] = 2,
			        ["Fishing bait"] = 1000,
			        ["Knife"] = 1,
			    },
			},
			
			advanced = {
			    materials = {
			        ["Camphor plank"] = 10,
			        ["Adamantite nails"] = 40,
			        ["Steel bar"] = 2,
			        ["Fishing bait"] = 1000,
			        ["Knife"] = 1,
			    },
			},
			
			spreader = {
			    materials = {
			        ["Ironwood plank"] = 10,
			        ["Rune nails"] = 40,
			        ["Cupronickel bar"] = 5,
			        ["Fishing bait"] = 10000,
			        ["Narwhal horn knife"] = 1,
			    },
			},
		},
	},
    windCatcher = {
	    hasTiers = true,
		    tiers = {
		        wind = {
		            materials = {
		                ["Teak plank"] = 4,
		                ["Steel nails"] = 16,
		                ["Steel bar"] = 8,
		                ["Lead bar"] = 4,
		                ["Air rune"] = 10000,
		            },
		        },
		
		        gale = {
		            materials = {
		                ["Camphor plank"] = 4,
		                ["Adamantite nails"] = 16,
		                ["Adamantite bar"] = 8,
		                ["Cupronickel bar"] = 4,
		                ["Air rune"] = 25000,
		                ["Swift albatross feather"] = 5,
		            },
		        },
		    },
		},
    teleportationFocus = {
	    hasTiers = true,
		    tiers = {
		        teleportation = {
		            materials = {
		                ["Mahogany plank"] = 8,
		                ["Mithril nails"] = 32,
		                ["Lead bar"] = 4,
		                ["Magic stone"] = 1,
		            },
		        },
		
		        greater = {
		            materials = {
		                ["Ironwood plank"] = 8,
		                ["Rune nails"] = 32,
		                ["Cupronickel bar"] = 4,
		                ["Magic stone"] = 2,
		                ["Bottled storm"] = 1,
		            },
		        },
		    },
		},
	fathomStone = {
		hasTiers = true,
			tiers = {
				stone = {
					materials = {
						["Camphor plank"] = 10,
						["Adamantite nails"] = 40,
						["Molten glass"] = 4,
						["Cupronickel bar"] = 2,
					},
				},
		
				pearl = {
					materials = {
						["Rosewood plank"] = 10,
						["Dragon nails"] = 40,
						["Dragon metal sheet"] = 2,
						["Echo pearl"] = 1,
					},
				},
			},
		},
	crystalExtractor = {
	    hasTiers = false,
	    materials = {
	        ["Ironwood plank"] = 6,
	        ["Cupronickel bar"] = 5,
	        ["Magic stone"] = 2,
	    },
	},
	
	range = {
	    hasTiers = false,
	    materials = {
	        ["Steel bar"] = 4,
	        ["Charcoal"] = 2,
	        ["Tinderbox"] = 1,
	    },
	},
	
	keg = {
	    hasTiers = false,
	    materials = {
	        ["Oak plank"] = 5,
	        ["Iron nails"] = 20,
	    },
	},
	
	anchor = {
	    hasTiers = false,
	    materials = {
	        ["Steel bar"] = 8,
	        ["Lead bar"] = 6,
	        ["Rope"] = 1,
	    },
	},
	
	ballisticAttractor = {
	    hasTiers = false,
	    materials = {
	        ["Mahogany plank"] = 10,
	        ["Water rune"] = 5000,
	        ["Law rune"] = 1000,
	        ["Lead bar"] = 5,
	        ["Steel bar"] = 5,
	    },
	},
	
	bosunsWorkbench = {
	    hasTiers = false,
	    materials = {
	        ["Camphor plank"] = 6,
	        ["Adamantite nails"] = 24,
	        ["Lead bar"] = 5,
	    },
	},
}

p.facilityGroups = {
    chum = {
        "chumStation",
    },

    miscellaneous = {
        "windCatcher",
        "crystalExtractor",
        "teleportationFocus",
        "fathomStone",
        "bosunsWorkbench",
        "ballisticAttractor",
        "salvagingStation",
        "range",
        "keg",
    },

    miscellaneousAnchor = {
        "windCatcher",
        "crystalExtractor",
        "teleportationFocus",
        "fathomStone",
    },
}

p.hotspotRules = {
    raft = {
        [1] = {
            "cargoHold", "cannon", "salvagingHook",
            "windCatcher", "galeCatcher", "range",
            "keg", "teleportationFocus",
            "greaterTeleportationFocus",
        },
    },

    skiff = {
        [1] = { "cargoHold" },
        [3] = { "salvagingHook", "trawlingNet" },
        [4] = { "chum" },
        [5] = { "chum", "miscellaneous" },
        [6] = { "cannon", "miscellaneous" },
        [7] = { "anchor", "miscellaneousAnchor" },
    },

    sloop = {
        [1] = { "cargoHold" },
        [3] = { "salvagingHook", "trawlingNet" },
        [4] = { "salvagingHook", "trawlingNet" },
        [5] = { "chum", "miscellaneous" },
        [6] = { "chum", "miscellaneous" },
        [7] = { "cannon", "miscellaneous" },
        [8] = { "cannon", "miscellaneous" },
        [9] = { "cannon", "ballisticAttractor" },
        [10] = { "cannon", "ballisticAttractor" },
        [11] = { "miscellaneous" },
        [12] = { "miscellaneous" },
        [13] = { "anchor", "miscellaneousAnchor" },
    },
}

return p