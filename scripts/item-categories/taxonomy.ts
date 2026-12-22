/**
 * The item taxonomy. Two kinds of groups:
 *
 * - **sector** groups partition the market: every GE item gets exactly one
 *   *primary* category — the first sector category (in declaration order)
 *   whose rule matches. Use these for treemap grouping (sector › category).
 * - **facet** groups are overlapping indexes (slot, tier, skill, flags…). An
 *   item can sit in any number of them; they never affect the primary pick.
 *
 * Every rule reads only local wiki data (navboxes, collection log, explicit
 * page categories, infobox bonuses, recipes, skill resources, drop tables).
 */
import { type ItemContext } from "./context";
import {
  type Rule,
  all,
  referenced,
  any,
  armourSlot,
  clog,
  equipped,
  except,
  flag,
  gathered,
  made,
  name,
  nav,
  navNamed,
  not,
  option,
  slot,
  style,
  used,
  wcat,
  weaponSlot,
} from "./rules";

export interface CategoryDef {
  id: string;
  label: string;
  description?: string;
  rule: Rule;
}

export interface GroupDef {
  id: string;
  label: string;
  kind: "sector" | "facet";
  description: string;
  categories: CategoryDef[];
}

const cat = (id: string, label: string, rule: Rule, description?: string): CategoryDef => ({
  id,
  label,
  rule,
  description,
});

const slug = (s: string) =>
  s
    .toLowerCase()
    .replace(/['’]/g, "")
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-|-$/g, "");

/** Boss/content navbox groups that hold drops (not NPC/location/music lists). */
const DROP_PATHS =
  /reward|drop|unique|item|equipment|armour|weapon|godsword|signature|jar|pet|ring|shield|other/;

/**
 * Navbox groups that list generic stock a reward shop/activity also hands out
 * (runes, raw fish, ores, iron darts…), or ordinary items an activity uses
 * (Trouble Brewing / Castle Wars "gameplay items": logs, tinderbox, pickaxe;
 * Perilous Moons talismans) — those items belong to their own sector.
 */
const GENERIC_PATHS =
  /runes|raw fish|ores|resources|> weapons$|batta|crunch|cocktail|gnomebowl|supplies|junk|gameplay items|talismans/;

/** One category per collection-log tab, optionally widened with the content's own navbox. */
function clogCat(tab: string, navboxes: string[] = [], label = tab, id = slug(tab)): CategoryDef {
  const rules: Rule[] = [
    clog(tab),
    ...navboxes.map((n) => except(nav(n, DROP_PATHS), nav(n, GENERIC_PATHS))),
  ];
  return cat(
    id,
    label,
    any(...rules),
    `Collection log "${tab}" tab${navboxes.length ? ` + {{${navboxes.join("}}, {{")}}} navbox drops` : ""}`,
  );
}

// ─── Sectors ────────────────────────────────────────────────────────────────

const ITEM_SETS: GroupDef = {
  id: "item-sets",
  label: "Item sets",
  kind: "sector",
  description: "Grand Exchange item set packs (exchangeable at the GE clerk).",
  categories: [
    cat("barrows-sets", "Barrows sets", nav("Item set", /^barrows/)),
    cat("boss-armour-sets", "Boss armour sets", nav("Item set", /^moons of peril|^dagannoth/)),
    cat("league-sets", "League relic hunter sets", nav("Item set", /^relic hunter/)),
    cat("treasure-trail-sets", "Treasure Trail sets", nav("Item set", /^treasure trails/)),
    cat("melee-sets", "Melee armour sets", nav("Item set", /^standard > melee/)),
    cat("ranged-sets", "Ranged armour sets", nav("Item set", /^standard > ranged/)),
    cat("magic-sets", "Magic armour sets", nav("Item set", /^standard > magic/)),
    cat(
      "other-sets",
      "Other sets",
      any(
        nav("Item set"),
        flag("all-sets.json set", (c) => c.isSet),
        name(/ (armour )?set( \([a-z]+\))?$/i),
      ),
    ),
  ],
};

const RAIDS: GroupDef = {
  id: "raids",
  label: "Raids",
  kind: "sector",
  description: "Raid uniques from the Collection log Raids tabs and the raid navboxes.",
  categories: [
    clogCat("Chambers of Xeric", ["Chambers of Xeric"]),
    clogCat("Theatre of Blood", ["Theatre of Blood"]),
    clogCat("Tombs of Amascut", ["Tombs of Amascut"]),
    clogCat("The Fractured Archive"),
  ],
};

const PVM: GroupDef = {
  id: "pvm",
  label: "Bossing (PvM)",
  kind: "sector",
  description:
    "Boss uniques — one index per Collection log boss tab, widened with the boss navbox drops.",
  categories: [
    clogCat("Nex", [], "Nex"),
    cat(
      "god-wars-dungeon",
      "God Wars Dungeon",
      any(
        clog("General Graardor", "Commander Zilyana", "Kree'arra", "K'ril Tsutsaroth"),
        nav("God Wars Dungeon", /^items/),
      ),
      "GWD generals (Graardor, Zilyana, Kree'arra, K'ril) + {{God Wars Dungeon}} items",
    ),
    clogCat("Corporeal Beast", ["Corporeal Beast"]),
    clogCat("Barrows Chests", ["Barrows equipment", "Barrows"], "Barrows"),
    cat(
      "desert-treasure-ii",
      "Desert Treasure II bosses",
      any(
        clog("Duke Sucellus", "The Leviathan", "Vardorvis", "The Whisperer"),
        nav("The Forgotten Four", /^rewards/),
      ),
      "Duke Sucellus, The Leviathan, Vardorvis, The Whisperer + {{The Forgotten Four}} rewards",
    ),
    clogCat("Zulrah", ["Zulrah"]),
    clogCat("Vorkath", ["Vorkath"]),
    clogCat("The Nightmare", ["The Nightmare"]),
    cat(
      "dagannoth-kings",
      "Dagannoth Kings",
      any(
        clog("Dagannoth Kings"),
        nav("Dagannoth Kings", DROP_PATHS),
        nav("Waterbirth Island", /^dagannoth kings|rock-shell|skeletal|spined/),
      ),
      'Collection log "Dagannoth Kings" + {{Waterbirth Island}} rock-shell/spined/skeletal armour',
    ),
    clogCat("Yama", ["Yama"]),
    clogCat("The Mad Angel"),
    clogCat("Araxxor", ["Araxxor"]),
    clogCat("Phantom Muspah", ["Phantom Muspah"]),
    clogCat("Moons of Peril", ["Neypotzli", "Perilous Moons"]),
    clogCat("Fortis Colosseum", ["Fortis Colosseum"]),
    clogCat("The Hueycoatl", ["The Hueycoatl"]),
    clogCat("Royal Titans", ["Royal Titans"]),
    clogCat("Doom of Mokhaiotl", ["Doom of Mokhaiotl"]),
    clogCat("Amoxliatl"),
    clogCat("Brutus", ["Brutus"]),
    clogCat("Shellbane Gryphon"),
    clogCat("The Gauntlet", ["The Gauntlet"]),
    clogCat("Kalphite Queen", ["Kalphite"]),
    clogCat("King Black Dragon"),
    clogCat("Giant Mole"),
    clogCat("Sarachnis"),
    clogCat("Scurrius"),
    clogCat("Skotizo"),
    clogCat("Obor"),
    clogCat("Bryophyta"),
    clogCat("Hespori"),
    clogCat("Deranged archaeologist"),
    clogCat("Maggot King"),
    clogCat("The Fight Caves"),
    clogCat("The Inferno"),
    clogCat("TzHaar"),
    clogCat("Tormented Demons", ["Tormented Demons"]),
    clogCat("Glough's Experiments", ["Gorillas"], "Demonic gorillas (Glough's Experiments)"),
    clogCat("Cyclopes", [], "Warriors' Guild cyclopes"),
    cat("boss-jars", "Boss jars", nav("Jars", /^boss drops/)),
    cat("visages", "Visages", nav("Visage")),
    clogCat("Miscellaneous", [], "Rare monster drops (clog Miscellaneous)", "miscellaneous-drops"),
  ],
};

const SLAYER_BOSS_TABS = [
  "Abyssal Sire",
  "Alchemical Hydra",
  "Cerberus",
  "Grotesque Guardians",
  "Kraken",
  "Thermonuclear Smoke Devil",
];

const SLAYER: GroupDef = {
  id: "slayer",
  label: "Slayer",
  kind: "sector",
  description: "Slayer bosses, slayer-monster uniques and slayer equipment.",
  categories: [
    clogCat("Abyssal Sire", ["Abyssal Sire"]),
    clogCat("Alchemical Hydra", ["Alchemical Hydra"]),
    clogCat("Cerberus", ["Cerberus"]),
    clogCat("Grotesque Guardians", ["Grotesque Guardians"]),
    clogCat("Kraken", ["Kraken Cove"]),
    clogCat("Thermonuclear Smoke Devil"),
    clogCat("Slayer", [], "Slayer monster drops", "slayer-drops"),
    cat(
      "slayer-equipment",
      "Slayer equipment",
      any(nav("Slayer equipment"), wcat("Slayer boosting items")),
    ),
  ],
};

const PVP: GroupDef = {
  id: "pvp",
  label: "PvP & Wilderness",
  kind: "sector",
  description:
    "Wilderness bosses and monsters, PvP minigames (LMS, Bounty Hunter, Deadman) and wilderness-only supplies.",
  categories: [
    cat(
      "wilderness-bosses",
      "Wilderness bosses",
      any(
        clog(
          "Callisto and Artio",
          "Venenatis and Spindel",
          "Vet'ion and Calvar'ion",
          "Scorpia",
          "Chaos Elemental",
          "Chaos Fanatic",
          "Crazy archaeologist",
        ),
        nav("Wilderness bosses", /^rewards/),
      ),
    ),
    clogCat("Revenants", ["Revenant Caves"]),
    clogCat("Elder Chaos Druids", [], "Elder Chaos druids"),
    cat(
      "last-man-standing",
      "Last Man Standing",
      any(clog("Last Man Standing"), nav("Last Man Standing")),
    ),
    cat(
      "bounty-hunter",
      "Bounty Hunter",
      any(nav("Bounty Hunter"), name(/^(vesta's|statius's|zuriel's|morrigan's) /i)),
    ),
    cat("deadman", "Deadman", navNamed(/^deadman/)),
    cat("blighted-supplies", "Blighted supplies", any(nav("Blighted items"), name(/^blighted /i))),
    cat(
      "wilderness-content",
      "Other wilderness items",
      any(nav("Wilderness content"), nav("Rings", /^wilderness/)),
    ),
  ],
};

const CLUE_TIERS = ["Beginner", "Easy", "Medium", "Hard", "Elite", "Master"];

const CLUES: GroupDef = {
  id: "clues",
  label: "Treasure Trails",
  kind: "sector",
  description:
    "Clue scroll rewards by tier (Collection log TT tabs ∪ the per-tier clue reward navboxes).",
  categories: [
    ...CLUE_TIERS.map((t) =>
      cat(
        slug(`${t} clues`),
        `${t} clue rewards`,
        any(clog(`${t} Treasure Trails`, `${t} Treasure Trails (Rare)`), nav(`${t} clue rewards`)),
      ),
    ),
    cat(
      "shared-clue-rewards",
      "Shared clue rewards",
      any(clog("Shared Treasure Trail Rewards", "Scroll Cases"), nav("Universal clue rewards")),
    ),
  ],
};

const MINIGAMES: GroupDef = {
  id: "minigames",
  label: "Minigames",
  kind: "sector",
  description:
    "Minigame reward shops and drops (Collection log Minigames tabs + minigame navboxes).",
  categories: [
    clogCat("Barbarian Assault", ["Barbarian Assault"]),
    clogCat("Castle Wars", ["Castle Wars"]),
    clogCat("Soul Wars"),
    clogCat("Pest Control"),
    clogCat("Guardians of the Rift", ["Guardians of the Rift"]),
    clogCat("Tithe Farm", ["Tithe Farm"]),
    clogCat("Mahogany Homes"),
    clogCat("Giants' Foundry", ["Giants' Foundry"]),
    clogCat("Volcanic Mine"),
    clogCat("Trouble Brewing", ["Trouble Brewing"]),
    clogCat("Shades of Mort'ton", ["Shades of Mort'ton (minigame)", "Shades of Mort'ton"]),
    clogCat("Hallowed Sepulchre", ["Hallowed Sepulchre"]),
    clogCat("Magic Training Arena", ["Mage Training Arena"]),
    cat("nightmare-zone", "Nightmare Zone", nav("Nightmare Zone", /^rewards > upgrades/)),
    clogCat("Fishing Trawler", ["Fishing Trawler"]),
    clogCat("Gnome Restaurant", ["Gnome Restaurant"]),
    clogCat("Brimhaven Agility Arena", ["Brimhaven Agility Arena"]),
    clogCat("Rogues' Den"),
    clogCat("Temple Trekking", ["Temple Trekking"]),
    clogCat("Mastering Mixology", ["Mastering Mixology"]),
    clogCat("Vale Totems", ["Vale Totems"]),
    clogCat("Barracuda Trials"),
    clogCat("Champion's Challenge"),
    cat("pyramid-plunder", "Pyramid Plunder", nav("Pyramid Plunder")),
    // Only the Cleanup navbox: {{Tai Bwo Wannai Trio}} links whole spear/hasta pages (all poison variants).
    cat("tai-bwo-wannai", "Tai Bwo Wannai Cleanup", nav("Tai Bwo Wannai Cleanup")),
  ],
};

const ACTIVITIES: GroupDef = {
  id: "skilling-activities",
  label: "Skilling bosses & activities",
  kind: "sector",
  description:
    "Skilling bosses and skilling activity rewards (Collection log Other / skilling tabs).",
  categories: [
    clogCat("Wintertodt", ["Wintertodt"]),
    clogCat("Tempoross", ["Tempoross"]),
    clogCat("Zalcano", ["Zalcano"]),
    clogCat("Forestry", ["Forestry"]),
    clogCat("Motherlode Mine"),
    clogCat("Shooting Stars"),
    clogCat("Camdozaal"),
    clogCat("Aerial Fishing"),
    clogCat("Hunter Guild", ["Hunter Guild"]),
    clogCat("Rooftop Agility"),
    clogCat("Colossal Wyrm Agility", ["Colossal Wyrm Agility Course"]),
    clogCat("Chompy Bird Hunting", ["Big Chompy Bird Hunting"]),
    cat(
      "sailing-activities",
      "Sailing activities",
      clog("Sea Treasures", "Ocean Encounters", "Sailing Miscellaneous", "Boat Paints"),
    ),
    clogCat("Creature Creation"),
    clogCat("Skilling Pets"),
    clogCat("Shayzien Armour"),
    clogCat("Monkey Backpacks"),
    clogCat("Random Events", ["Random events"]),
    cat(
      "specimen-cleaning",
      "Varrock Museum finds",
      nav("Specimen cleaning", /components|^rewards > other/),
    ),
    // {{Fossil Island}} also lists generic resources (ash, calcite, seaweed spores) — keep its gear only.
    cat(
      "fossil-island",
      "Fossil Island",
      any(nav("Fossil Island fossils"), all(equipped, nav("Fossil Island"))),
    ),
    cat(
      "other-clog",
      "Other collection log",
      clog("Lost Schematics", "My Notes", "Fossil Island Notes", "All Pets"),
    ),
  ],
};

const COSMETICS: GroupDef = {
  id: "cosmetics",
  label: "Cosmetics & collectibles",
  kind: "sector",
  description: "Discontinued rares, holiday and league rewards, ornament kits, dyes and fashion.",
  categories: [
    cat(
      "discontinued-rares",
      "Discontinued rares",
      any(
        nav("Unobtainable items"),
        navNamed(/event rewards$|^\d{4} .*event$/),
        nav("Diango's Toy Store"),
      ),
      "{{Unobtainable items}}, holiday event navboxes, Diango's Toy Store",
    ),
    cat("league-rewards", "League rewards", navNamed(/league$|^grid master$/)),
    cat(
      "ornament-kits",
      "Ornament kits",
      any(nav("Ornament kits"), wcat("Ornament kits"), name(/ornament kit|\(or\)$/i)),
    ),
    cat("dyes", "Dyes & paints", any(nav("Dye"), wcat("Dye"), name(/ (dye|paint)$/i))),
    cat("team-capes", "Team capes", nav("Team Capes")),
    cat("masks", "Masks", any(nav("Mask"), wcat("Masks"))),
    cat(
      "clothing",
      "Clothing & outfits",
      any(
        nav("Canifis robes"),
        nav("Gnome robes"),
        nav("Pirate clothing"),
        nav("Villager clothing"),
        nav("Dwarven clothing"),
        nav("Desert heat gear"),
        nav("Boater"),
        nav("Headband"),
        nav("Cavalier"),
        nav("Patchy", /eyepatch/),
        nav("Lliann's Wares"),
        nav("Snail", /^snelms/),
      ),
    ),
    cat("flowers", "Flowers (held)", all(weaponSlot, name(/flowers$/i))),
    cat(
      "emotes-and-overrides",
      "Emote enhancers & animation overrides",
      any(wcat("Emote enhancers"), wcat("Walk animation modifiers")),
    ),
    cat("pet-fish", "Pet fish", nav("Pet fish")),
  ],
};

// Shared by the ammunition sector and the "All ammunition" rollup.
const DARTS = all(weaponSlot, any(nav("Ranged weapons", /darts/), name(/\bdart\b/i)));
const THROWN = all(weaponSlot, any(nav("Ranged weapons", /throwing/), name(/knife|thrownaxe/i)));
const CANNONBALLS = any(nav("Ship combat", /^cannonballs/), name(/cannonball|chainshot/i));

const AMMO: GroupDef = {
  id: "ammunition",
  label: "Ammunition & thrown",
  kind: "sector",
  description: "Arrows, bolts, darts, knives, javelins, chinchompas and cannonballs.",
  categories: [
    cat("arrows", "Arrows", all(slot("ammo"), any(nav("Arrow"), name(/arrow/i)))),
    cat("dragon-gem-bolts", "Dragon gem-tipped bolts", nav("Bolts", /^dragon gem-tipped/)),
    cat("gem-bolts", "Gem-tipped bolts", nav("Bolts", /^gem-tipped/)),
    cat("bolts", "Bolts", all(slot("ammo"), any(nav("Bolts"), name(/bolts?\b/i)))),
    cat("darts", "Darts", DARTS),
    cat("knives-and-throwing-axes", "Throwing knives & axes", THROWN),
    cat(
      "javelins",
      "Javelins",
      all(slot("ammo"), any(nav("Javelin", /^javelins/), name(/javelin/i))),
    ),
    cat(
      "chinchompas",
      "Chinchompas",
      all(weaponSlot, any(nav("Chinchompas"), name(/chinchompa/i))),
    ),
    cat("cannonballs", "Cannonballs", CANNONBALLS),
    cat(
      "dwarf-multicannon",
      "Dwarf multicannon",
      any(nav("Cannon"), nav("Dwarf Cannon"), name(/^cannon (base|stand|barrels|furnace)$/i)),
    ),
    cat("salamander-tar", "Salamander tar", all(slot("ammo"), name(/ tar$/i))),
    cat(
      "other-ammo",
      "Other ammunition",
      all(slot("ammo"), style("ranged", "none", "melee"), not(nav("Prayer items"))),
    ),
  ],
};

const POTIONS: GroupDef = {
  id: "potions",
  label: "Potions & drinks",
  kind: "sector",
  description: "Potions by use ({{Potions}} navbox groups), barbarian mixes, alcohol and teas.",
  categories: [
    cat("divine-potions", "Divine potions", nav("Potions", /^combat > divine/)),
    cat("barbarian-mixes", "Barbarian mixes", name(/ mix\(\d\)$/i)),
    cat("combat-potions", "Combat potions", nav("Potions", /^combat$/)),
    cat("restore-potions", "Restore & cure potions", nav("Potions", /^cure and recovery/)),
    cat(
      "skill-potions",
      "Skill boost potions",
      any(nav("Potions", /^skill boosts/), all(option("Drink"), name(/ mix \(\d\)$/i))),
    ),
    cat("weapon-poisons", "Weapon poisons", nav("Potions", /^weapon poisons/)),
    cat(
      "other-potions",
      "Other potions",
      any(nav("Potions", /^miscellaneous/), all(option("Drink"), name(/potion|\(\d\)$/i))),
    ),
    cat(
      "alcohol",
      "Alcohol",
      any(
        nav("Alcoholic beverages"),
        nav("Brewing", /ales/),
        nav("Gnome cooking", /^cocktails/),
        all(
          option("Drink"),
          name(
            /\b(ale|cider|stout|bitter|mead|folly|delight|respite|mind bomb|wine|whisky|rum|gin|brandy|vodka)\b/i,
          ),
        ),
      ),
    ),
    cat("tea-and-drinks", "Tea & other drinks", any(nav("Tea"), option("Drink"))),
  ],
};

const FOOD: GroupDef = {
  id: "food",
  label: "Food",
  kind: "sector",
  description: "Edible items — cooked fish/meat, pies, pizzas, gnome food, potatoes…",
  categories: [
    cat(
      "cooked-fish",
      "Cooked fish",
      any(nav("Fish", /cooked/), nav("Deep sea trawling", /cooked/)),
    ),
    cat("cooked-meat", "Cooked meat", nav("Meat", /^cooked/)),
    cat("pies", "Pies", nav("Pies", /^finished|^part/)),
    cat("pizzas", "Pizzas", all(nav("Pizza"), option("Eat"))),
    cat("potato-dishes", "Potato dishes", all(nav("Potatoes"), option("Eat"))),
    cat("kebabs", "Kebabs", all(nav("Kebabs"), option("Eat"))),
    cat(
      "gnome-food",
      "Gnome food",
      all(nav("Gnome cooking", /battas|crunchies|bowls/), option("Eat")),
    ),
    cat(
      "fruit",
      "Fruit",
      all(
        option("Eat"),
        any(
          wcat("Fruit"),
          nav("Gnome cooking", /fruits/),
          name(/^(banana|orange|lemon|lime|pineapple|papaya|watermelon|strawberry|dragonfruit)/i),
        ),
      ),
    ),
    cat(
      "baked-goods-and-stews",
      "Cakes, bread & stews",
      all(option("Eat"), name(/cake|bread|stew|curry|chocolate|sandwich|roll$/i)),
    ),
    cat(
      "other-food",
      "Other food",
      except(
        any(
          option("Eat"),
          wcat("Food"),
          flag("edible", (c) => c.item.isEdible),
        ),
        name(/^raw /i),
      ),
    ),
  ],
};

const MAGIC: GroupDef = {
  id: "runes-teleports",
  label: "Runes & teleports",
  kind: "sector",
  description: "Runes ({{Runes}} groups), magic tablets and teleport items.",
  categories: [
    cat("elemental-runes", "Elemental runes", nav("Runes", /^elemental/)),
    cat("catalytic-runes", "Catalytic runes", nav("Runes", /^catalytic/)),
    cat("combination-runes", "Combination runes", nav("Runes", /^combination/)),
    cat(
      "teleport-tablets",
      "Teleport tablets",
      any(nav("Magic tablet", /^teleports/), nav("Teleportation items", /^magic tablets/)),
    ),
    cat("spell-tablets", "Other spell tablets", nav("Magic tablet")),
    cat("teleport-scrolls", "Teleport scrolls", nav("Teleportation items", /teleport scrolls/)),
    cat(
      "other-teleports",
      "Other teleport items",
      except(nav("Teleportation items"), slot("ring", "neck", "hands")),
    ),
  ],
};

const TOOLS: GroupDef = {
  id: "skilling-tools",
  label: "Skilling tools & outfits",
  kind: "sector",
  description: "Axes, pickaxes, fishing/hunter/farming equipment and skilling outfits.",
  categories: [
    cat("axes", "Axes & felling axes", any(nav("Axe"), nav("Forestry", /felling axes/))),
    cat("pickaxes", "Pickaxes", any(nav("Pickaxe"), nav("Mining", /^pickaxes/))),
    cat(
      "fishing-equipment",
      "Fishing equipment",
      except(nav("Fishing equipment"), nav("Fishing equipment", /^bait/)),
    ),
    cat(
      "hunter-equipment",
      "Hunter equipment",
      any(nav("Hunter", /^equipment|^hunter gear/), nav("Bird houses", /^houses/)),
    ),
    cat("farming-tools", "Farming tools", nav("Farming tools", /^equipment|^storage|^others/)),
    cat("light-sources", "Light sources", nav("Light sources")),
    cat("thieving-tools", "Thieving tools", any(nav("Blackjack"), name(/^lockpick$|stethoscope/i))),
    cat(
      "skilling-outfits",
      "Skilling outfits & equipment",
      any(
        nav("Skilling equipment"),
        all(
          equipped,
          any(
            wcat("Woodcutting boosting items"),
            wcat("Fishing boosting items"),
            wcat("Mining boosting items"),
            wcat("Hunter boosting items"),
            wcat("Farming boosting items"),
          ),
        ),
      ),
    ),
    cat(
      "general-tools",
      "General & crafting tools",
      any(nav("Tools"), nav("Mould"), wcat("Tools"), wcat("Moulds")),
    ),
  ],
};

const JEWELLERY: GroupDef = {
  id: "jewellery",
  label: "Jewellery",
  kind: "sector",
  description: "Rings, amulets, necklaces and bracelets (teleport jewellery split out).",
  categories: [
    cat(
      "teleport-jewellery",
      "Teleport jewellery",
      all(
        nav("Teleportation items", /^ring slot|^neck slot|^hands slot/),
        slot("ring", "neck", "hands"),
      ),
    ),
    cat("rings", "Rings", any(nav("Rings"), slot("ring"))),
    cat("amulets", "Amulets", any(nav("Amulets"), all(slot("neck"), name(/amulet/i)))),
    cat("necklaces", "Necklaces", any(nav("Necklace"), slot("neck"))),
    cat("bracelets", "Bracelets", any(nav("Bracelet"), all(slot("hands"), name(/bracelet/i)))),
  ],
};

const melee = (n: string, path: RegExp) => all(weaponSlot, nav(n, path));

const WEAPONS: GroupDef = {
  id: "weapons",
  label: "Weapons",
  kind: "sector",
  description:
    "Weapons by type ({{Slash/Stab/Crush weapons}}, {{Ranged weapons}}, {{Magic weapons}}), fallback by combat style.",
  categories: [
    cat("godswords", "Godswords", melee("Slash weapons", /godswords/)),
    cat("two-handed-swords", "Two-handed swords", melee("Slash weapons", /^two-handed sword/)),
    cat("scimitars", "Scimitars", melee("Slash weapons", /^scimitar/)),
    cat("longswords", "Longswords", melee("Slash weapons", /^longsword/)),
    cat("battleaxes", "Battleaxes", melee("Slash weapons", /^battleaxe/)),
    cat("claws", "Claws", melee("Slash weapons", /^claws/)),
    cat("halberds", "Halberds", melee("Slash weapons", /^halberd/)),
    cat("daggers", "Daggers", melee("Stab weapons", /^daggers/)),
    cat("swords", "Swords & rapiers", melee("Stab weapons", /^swords/)),
    cat("spears-and-hastae", "Spears & hastae", melee("Stab weapons", /^spears|^hastae/)),
    cat("maces", "Maces", melee("Crush weapons", /^mace/)),
    cat("warhammers", "Warhammers", melee("Crush weapons", /^warhammer/)),
    cat("mauls", "Mauls", melee("Crush weapons", /^maul/)),
    cat("kitchen-weaponry", "Kitchen weaponry", all(weaponSlot, nav("Kitchen weaponry"))),
    cat("other-melee-weapons", "Other melee weapons", all(weaponSlot, style("melee"))),
    cat("shortbows", "Shortbows", all(weaponSlot, nav("Ranged weapons", /shortbows/))),
    cat("longbows", "Longbows", all(weaponSlot, nav("Ranged weapons", /longbows|composite/))),
    cat("special-bows", "Special bows", all(weaponSlot, nav("Ranged weapons", /special bows/))),
    cat(
      "crossbows",
      "Crossbows & ballistae",
      all(weaponSlot, any(nav("Ranged weapons", /^crossbows/), nav("Crossbow"))),
    ),
    cat("blowpipes", "Blowpipes", all(weaponSlot, nav("Ranged weapons", /blowpipes/))),
    cat("salamanders", "Salamanders", all(weaponSlot, nav("Salamanders"))),
    cat("other-ranged-weapons", "Other ranged weapons", all(weaponSlot, style("ranged"))),
    cat(
      "powered-staves",
      "Powered staves",
      all(weaponSlot, nav("Magic weapons", /^powered staves/)),
    ),
    cat(
      "battlestaves",
      "Battlestaves & mystic staves",
      all(weaponSlot, nav("Magic weapons", /^battlestaves|^mystic staves/)),
    ),
    cat("staves", "Staves", all(weaponSlot, nav("Magic weapons", /^staves|^bladed staves/))),
    cat("wands", "Wands", all(weaponSlot, nav("Magic weapons", /^wands/))),
    cat("other-magic-weapons", "Other magic weapons", all(weaponSlot, style("magic"))),
    cat("other-weapons", "Other weapons", weaponSlot),
  ],
};

const ARMOUR: GroupDef = {
  id: "armour",
  label: "Armour",
  kind: "sector",
  description:
    "Worn armour by combat style — navbox ({{Magic/Ranged armour}}, {{Prayer items}}, {{Strength armour}}) then bonus dominance.",
  categories: [
    cat(
      "prayer-armour",
      "Prayer gear",
      any(
        all(armourSlot, nav("Prayer items")),
        all(slot("ammo"), nav("Prayer items")),
        all(armourSlot, style("prayer")),
      ),
    ),
    cat("magic-armour", "Magic armour", all(armourSlot, any(nav("Magic armour"), style("magic")))),
    cat(
      "ranged-armour",
      "Ranged armour",
      all(armourSlot, any(nav("Ranged armour"), style("ranged"))),
    ),
    cat(
      "melee-armour",
      "Melee armour",
      all(armourSlot, any(nav("Strength armour"), wcat("Melee armour"), style("melee"))),
    ),
    cat(
      "cosmetic-wearables",
      "Cosmetic wearables",
      except(any(armourSlot, slot("ammo"), equippedNoStats()), nav("Runecraft")),
    ),
  ],
};

function equippedNoStats(): Rule {
  return flag("equipable without bonuses", (c) => c.item.isEquipable && !c.item.equipmentStats);
}

const RESOURCES: GroupDef = {
  id: "skilling-resources",
  label: "Skilling resources",
  kind: "sector",
  description: "Raw materials and intermediates, grouped by the skill that consumes them.",
  categories: [
    // Prayer
    cat(
      "bones-and-ashes",
      "Bones & ashes",
      any(nav("Remains"), option("Bury", "Scatter"), wcat("Bones")),
    ),
    cat("ensouled-heads", "Ensouled heads", any(nav("Ensouled heads"), wcat("Ensouled heads"))),
    // Runecraft
    cat("runecraft-supplies", "Essence, talismans & tiaras", nav("Runecraft")),
    // Herblore
    cat("grimy-herbs", "Grimy herbs", nav("Herb", /grimy/)),
    cat(
      "clean-herbs",
      "Clean herbs",
      any(nav("Herb", /clean|special/), nav("Farming produce", /^herbs/)),
    ),
    cat("unfinished-potions", "Unfinished potions", nav("Potions", /^unfinished/)),
    cat(
      "herblore-secondaries",
      "Herblore secondaries",
      any(nav("Herblore secondaries"), nav("Barbarian Training", /^herblore/)),
    ),
    // Farming
    cat("herb-seeds", "Herb seeds", nav("Seeds", /^herb/)),
    cat(
      "tree-seeds",
      "Tree & fruit tree seeds",
      nav("Seeds", /^tree|^fruit tree|hardwood|other trees|cacti/),
    ),
    cat(
      "allotment-seeds",
      "Allotment, flower, hop & bush seeds",
      nav("Seeds", /^allotment|^flower|^hop|^bush/),
    ),
    cat(
      "special-seeds",
      "Special seeds",
      any(nav("Seeds"), nav("Sailing resources", /^farming > seeds|corals/), nav("Coral farming")),
    ),
    cat("saplings", "Saplings", any(nav("Sapling"), nav("Sailing resources", /saplings/))),
    cat(
      "farming-produce",
      "Farming produce",
      any(nav("Farming produce"), nav("Flowers"), nav("Tree roots")),
    ),
    cat(
      "farming-supplies",
      "Compost & farming supplies",
      any(nav("Farming tools", /^compost|^disease/), nav("Bagged")),
    ),
    // Gathering
    cat(
      "logs",
      "Logs",
      any(
        nav("Logs"),
        nav("Sailing resources", /^woodcutting/),
        all(gathered("Woodcutting"), name(/logs$/i)),
      ),
    ),
    cat(
      "ores",
      "Ores & minerals",
      any(
        nav("Mining", /^ores|^salts|^other mineables/),
        nav("Sailing resources", /^mining/),
        all(gathered("Mining"), name(/ ore$/i)),
      ),
    ),
    cat("bars", "Bars", any(nav("Bar"), all(made("Smithing"), name(/ bar$/i)))),
    cat("gems", "Gems", any(nav("Gems"), nav("Mining", /^gems/), name(/^uncut /i))),
    cat(
      "raw-fish",
      "Raw fish",
      any(
        nav("Fish", /raw|leaping|aerial/),
        nav("Deep sea trawling", /raw|^fish/),
        nav("Sailing resources", /^fishing/),
        all(gathered("Fishing"), name(/^raw /i)),
      ),
    ),
    cat("fishing-bait", "Fishing bait", nav("Fishing equipment", /^bait/)),
    cat("raw-meat", "Raw meat", nav("Meat", /^raw/)),
    cat(
      "cooking-ingredients",
      "Cooking ingredients",
      any(
        nav("Pies", /ingredients|raw/),
        nav("Pizza"),
        nav("Potatoes", /toppings|ingredients/),
        nav("Gnome cooking", /ingredients|pre-made/),
        nav("Bowls"),
        nav("Kebabs"),
        nav("Spice"),
        used("Cooking"),
      ),
    ),
    cat("brewing-ingredients", "Brewing ingredients", nav("Brewing", /^ingredients/)),
    // Crafting
    cat("hides-and-leather", "Hides & leather", any(nav("Hide"), nav("Leather"), nav("Furs"))),
    cat("glass-and-pottery", "Glass & pottery", any(nav("Glass"), nav("Pottery"))),
    cat("battlestaff-orbs", "Orbs", nav("Orb")),
    cat(
      "crafting-materials",
      "Crafting materials",
      any(
        nav("Silver", /^crafted$/),
        nav("Sailing resources", /^crafting/),
        wcat("Crafting items"),
      ),
    ),
    // Fletching
    cat(
      "fletching-components",
      "Fletching components",
      any(
        nav("Fletching"),
        nav("Arrow", /arrowtips/),
        nav("Bolts", /bolt tips/),
        nav("Javelin", /tips/),
        nav("Crossbow", /limbs|stock|unstrung/),
        nav("Feather"),
        nav("Opal", /fletching/),
        navNamed(
          /^(jade|red topaz|sapphire|emerald|ruby|diamond|dragonstone|onyx|amethyst)$/,
          /fletching/,
        ),
        made("Fletching"),
      ),
    ),
    // Construction
    cat(
      "planks-and-nails",
      "Planks, nails & stonework",
      nav("Construction items", /^planks|^nails|^stonemason|^other/),
    ),
    cat("flatpacks", "Flatpacks", nav("Flatpacks")),
    // Hunter
    cat(
      "hunter-catches",
      "Hunter catches",
      any(
        nav("Hunter", /^drops/),
        nav("Hunter creatures"),
        nav("Sailing resources", /^hunter/),
        nav("Crab trapping"),
        nav("Furs"),
        nav("Bird houses", /^loot/),
      ),
    ),
    cat(
      "implings-and-nests",
      "Impling jars & bird nests",
      any(nav("Impling"), nav("Bird nest"), nav("Jars", /butterfly|impling/)),
    ),
    // Sailing
    cat(
      "shipbuilding",
      "Shipbuilding parts",
      any(nav("Shipbuilding"), nav("Sailing resources", /^construction/)),
    ),
    cat("ship-combat", "Ship combat supplies", nav("Ship combat")),
    cat("fish-crates", "Fish crates", nav("Deep sea trawling", /^crates/)),
    cat(
      "sailing-resources",
      "Other sailing resources",
      any(nav("Sailing resources"), nav("Sailing")),
    ),
    // Recipe fallbacks
    cat("smithing-products", "Other smithing products", made("Smithing")),
    cat("crafting-products", "Other crafting products", made("Crafting")),
    cat("herblore-products", "Other herblore products", made("Herblore")),
    cat(
      "other-recipe-inputs",
      "Other skilling inputs",
      flag("used in any recipe", (c) => c.usedIn.size > 0),
    ),
  ],
};

const OTHER: GroupDef = {
  id: "other",
  label: "Other",
  kind: "sector",
  description: "Quest-related items, keys, monster drops and everything the wiki doesn't classify.",
  categories: [
    cat("keys", "Keys", nav("Keys")),
    cat("currencies", "Currencies & tokens", nav("Currencies")),
    cat(
      "storage-items",
      "Storage items & containers",
      any(nav("Storage items"), nav("Buckets"), nav("Jugs")),
    ),
    cat(
      "books-and-notes",
      "Books, notes & scrolls",
      any(option("Read"), wcat("Texts and tomes"), name(/ note$|^old school bond$/i)),
    ),
    cat(
      "quest-items",
      "Quest items",
      flag("quest item / quest navbox", (c) => isQuestItem(c)),
    ),
    cat(
      "monster-drops",
      "Other monster drops",
      flag("dropped by a monster", (c) => c.droppedBy.size > 0),
    ),
    // Filled by build.ts with items no other sector category matched.
    cat("uncategorized", "Uncategorized", () => null),
  ],
};

let questNames: Set<string> = new Set();
export function setQuestNames(q: Set<string>) {
  questNames = q;
}
function isQuestItem(c: ItemContext): boolean {
  const q = c.item.quest?.trim().toLowerCase();
  if (q && q !== "no" && q !== "") return true;
  for (const n of c.navPaths.keys()) if (questNames.has(n)) return true;
  return false;
}

/** Sector order == primary-assignment priority. */
export const SECTORS: GroupDef[] = [
  ITEM_SETS,
  RAIDS,
  PVM,
  SLAYER,
  PVP,
  CLUES,
  MINIGAMES,
  ACTIVITIES,
  COSMETICS,
  AMMO,
  POTIONS,
  FOOD,
  MAGIC,
  TOOLS,
  JEWELLERY,
  WEAPONS,
  ARMOUR,
  RESOURCES,
  OTHER,
];

/** Clog tabs referenced by sector rules (snapshot before facets add their own references). */
export const SECTOR_CLOG_TABS = new Set(referenced.clogTabs);

// ─── Facets (overlapping indexes) ───────────────────────────────────────────

const SLOTS: GroupDef = {
  id: "equipment-slots",
  label: "Equipment slot",
  kind: "facet",
  description: "Worn slot from {{Infobox Bonuses}}.",
  categories: [
    ["head", "Head"],
    ["cape", "Cape"],
    ["neck", "Neck"],
    ["ammo", "Ammunition"],
    ["weapon", "Weapon (one-handed)"],
    ["2h", "Two-handed"],
    ["body", "Body"],
    ["shield", "Shield"],
    ["legs", "Legs"],
    ["hands", "Hands"],
    ["feet", "Feet"],
    ["ring", "Ring"],
  ].map(([s, l]) => cat(`slot-${s}`, l, slot(s))),
};

const STYLES: GroupDef = {
  id: "combat-style",
  label: "Combat style",
  kind: "facet",
  description: "Combat style of every equipable item (weapon category, then dominant bonus).",
  categories: [
    cat("melee-gear", "Melee gear", style("melee")),
    cat("ranged-gear", "Ranged gear", style("ranged")),
    cat("magic-gear", "Magic gear", style("magic")),
    cat(
      "prayer-gear",
      "Prayer gear",
      any(
        style("prayer"),
        all(
          flag("equipable", (c) => c.item.isEquipable),
          nav("Prayer items"),
        ),
      ),
    ),
  ],
};

const TIER_NAVBOXES: Array<[string, string, string?]> = [
  ["Bronze equipment", "Bronze"],
  ["Iron equipment", "Iron"],
  ["Steel equipment", "Steel"],
  ["Black equipment", "Black"],
  ["White equipment", "White"],
  ["Mithril equipment", "Mithril"],
  ["Adamant equipment", "Adamant"],
  ["Rune equipment", "Rune"],
  ["Granite items", "Granite"],
  ["Dragon equipment", "Dragon"],
  ["Obsidian equipment", "Obsidian"],
  ["Crystal items", "Crystal"],
  ["Barrows equipment", "Barrows"],
  ["3rd age equipment", "Third age"],
  ["Blessed dragonhide armour", "Blessed d'hide"],
  ["Vestment", "Vestments"],
  ["Heraldic armour", "Heraldic"],
  ["Mystic robes", "Mystic robes"],
  ["Infinity robes", "Infinity robes"],
  ["Splitbark armour", "Splitbark"],
  ["Fremennik armour", "Fremennik"],
  ["Temple knight armour", "Temple Knight"],
  ["Upgraded equipment", "Upgraded equipment"],
  ["Salamanders", "Salamanders"],
];

const TIERS: GroupDef = {
  id: "equipment-tiers",
  label: "Equipment families",
  kind: "facet",
  description: "Material tiers and named equipment families from their navboxes.",
  categories: [
    ...TIER_NAVBOXES.map(([n, l]) => cat(slug(l), l, nav(n))),
    ...["Ahrim", "Dharok", "Guthan", "Karil", "Torag", "Verac"].map((b) =>
      cat(
        `barrows-${slug(b)}`,
        `Barrows — ${b}`,
        nav("Barrows equipment", new RegExp(`^${b.toLowerCase()}`)),
      ),
    ),
    cat("gilded", "Gilded", navNamed(/clue rewards|equipment$/, /gilded/)),
    cat(
      "trimmed",
      "Trimmed & gold-trimmed",
      navNamed(/clue rewards|headgear|platebody|platelegs|plateskirt|kiteshield/, /trimmed/),
    ),
    cat(
      "god-armour",
      "God armour (rune / d'hide / vestments)",
      any(nav("Rune equipment", /god armour/), nav("Blessed dragonhide armour"), nav("Vestment")),
    ),
  ],
};

const ARMOUR_TYPES: GroupDef = {
  id: "armour-types",
  label: "Armour pieces",
  kind: "facet",
  description: "Armour piece navboxes ({{Platebody}}, {{Kiteshield}}, {{Boots}}...).",
  categories: [
    cat("melee-helms", "Melee helms", nav("Melee headgear")),
    cat("platebodies", "Platebodies", nav("Platebody")),
    cat("chainbodies", "Chainbodies", nav("Chainbody")),
    cat("platelegs", "Platelegs", nav("Platelegs")),
    cat("plateskirts", "Plateskirts", nav("Plateskirt")),
    cat("kiteshields", "Kiteshields", nav("Kiteshield")),
    cat("square-shields", "Square shields", nav("Square shield")),
    cat("boots", "Boots", nav("Boots")),
    cat("vambraces", "Vambraces", nav("Vambraces")),
    cat("capes", "Capes & cloaks", nav("Cape")),
    cat("weight-reducing", "Weight-reducing", nav("Weight")),
  ],
};

const GEM_FAMILIES: GroupDef = {
  id: "gem-families",
  label: "Gem & precious metal families",
  kind: "facet",
  description:
    "Everything in a gem/metal navbox: uncut/cut gem, jewellery, enchanted jewellery, bolt tips.",
  categories: [
    "Opal",
    "Jade",
    "Red topaz",
    "Sapphire",
    "Emerald",
    "Ruby",
    "Diamond",
    "Dragonstone",
    "Onyx",
    "Zenyte",
    "Amethyst",
    "Pearl",
    "Gold",
    "Silver",
  ].map((g) => cat(slug(g), g, nav(g))),
};

/** Poisoned weapon/ammo variant suffix: `(p)`, `(p+)`, `(p++)`, with or without a space. */
const POISONED = /\(p\+{0,2}\)/i;

const WEAPON_TRAITS: GroupDef = {
  id: "weapon-traits",
  label: "Weapon traits",
  kind: "facet",
  description: "Special attacks, poison, multi-hit and attribute affinities.",
  categories: [
    cat("special-attack", "Has a special attack", wcat("Weapons with Special attacks")),
    cat(
      "poison-weapons",
      "Inflicts poison",
      // The category sits on pages that also hold the unpoisoned base item
      // (Dragon dagger next to Dragon dagger(p)): keep only the (p) variants
      // there; pages without poisoned variants (Emerald bolts (e)) stay whole.
      except(
        wcat("Weapons that inflict poison"),
        all(
          not(name(POISONED)),
          flag("page has (p) variants", (c) => POISONED.test(c.page.text)),
        ),
      ),
    ),
    cat("multi-hit", "Multi-hit weapons", nav("Multi-hit weapons")),
    cat("defence-reduction", "Defence reduction", wcat("Defence reduction")),
    cat("demonbane", "Demonbane", nav("Attribute affinities", /^demonbane/)),
    cat("dragonbane", "Dragonbane", nav("Attribute affinities", /^dragonbane/)),
    cat(
      "vampyrebane",
      "Vampyre / silver",
      any(nav("Attribute affinities", /^vampyre/), nav("Darkness of Hallowvale")),
    ),
    cat("leafbane", "Leafbane", nav("Attribute affinities", /^leafbane/)),
    cat("self-damaging", "Self-damaging items", nav("Self-damaging items")),
    cat("charged-items", "Items with charges", wcat("Items with charges")),
  ],
};

const SKILL_NAMES = [
  "Attack",
  "Strength",
  "Defence",
  "Ranged",
  "Prayer",
  "Magic",
  "Runecraft",
  "Construction",
  "Hitpoints",
  "Agility",
  "Herblore",
  "Thieving",
  "Crafting",
  "Fletching",
  "Slayer",
  "Hunter",
  "Mining",
  "Smithing",
  "Fishing",
  "Cooking",
  "Firemaking",
  "Woodcutting",
  "Farming",
  "Sailing",
];

const SKILLS: GroupDef = {
  id: "skills",
  label: "Skills",
  kind: "facet",
  description:
    "Per-skill indexes: items produced by, consumed by, or gathered with each skill (recipes + skill resources).",
  categories: SKILL_NAMES.flatMap((s) => [
    cat(`${slug(s)}-products`, `${s}: products`, made(s), `Output of a ${s} recipe`),
    cat(`${slug(s)}-inputs`, `${s}: inputs`, used(s), `Input of a ${s} recipe`),
    cat(`${slug(s)}-gathered`, `${s}: gathered`, gathered(s), `Yielded by a ${s} resource node`),
  ]),
};

const FLAGS: GroupDef = {
  id: "flags",
  label: "Economy flags",
  kind: "facet",
  description: "Flags straight from page categories and infobox fields.",
  categories: [
    cat(
      "collection-log",
      "Collection log items",
      any(
        flag("in Module:Collection log/data.json", (c) => c.clogTabs.length > 0),
        wcat("Collection log items"),
      ),
    ),
    cat("ge-item-sink", "GE item sink", wcat("Items subject to Grand Exchange item sink")),
    cat("ge-tax-exempt", "GE tax exempt", wcat("Items exempt from Grand Exchange tax")),
    cat("temporary-boosts", "Temporary skill boosts", wcat("Temporary skill boost")),
    cat("costume-room", "Storable in the costume room", wcat("Items storable in the costume room")),
    cat(
      "potion-storage",
      "Storable in potion storage",
      wcat("Items storable in the potion storage"),
    ),
    cat(
      "upgrade-items",
      "Upgrade items",
      any(nav("Upgraded equipment", /^upgrade items/), wcat("Upgrade items")),
    ),
    cat(
      "members",
      "Members",
      flag("members", (c) => c.item.isMembers === true),
    ),
    cat(
      "f2p",
      "Free-to-play",
      flag("f2p", (c) => c.item.isMembers === false),
    ),
    cat(
      "set-components",
      "Item set components",
      flag("component of an item set", (c) => c.inSet),
    ),
    cat(
      "quest-related",
      "Quest-related",
      flag("quest item / quest navbox", (c) => isQuestItem(c)),
    ),
    cat(
      "stackable",
      "Stackable",
      flag("stackable", (c) => c.item.isStackable),
    ),
  ],
};

const ROLLUPS: GroupDef = {
  id: "content-rollups",
  label: "Content rollups",
  kind: "facet",
  description: "Broader content indexes spanning several sector categories.",
  categories: [
    cat(
      "all-raids",
      "All raids",
      clog("Chambers of Xeric", "Theatre of Blood", "Tombs of Amascut", "The Fractured Archive"),
    ),
    cat(
      "all-bosses",
      "All boss uniques",
      flag(
        "clog Bosses/Raids section",
        (c) => c.clogSections.has("bosses") || c.clogSections.has("raids"),
      ),
    ),
    cat("slayer-bosses", "Slayer bosses", clog(...SLAYER_BOSS_TABS)),
    cat(
      "wilderness",
      "Wilderness",
      any(
        clog(
          "Callisto and Artio",
          "Venenatis and Spindel",
          "Vet'ion and Calvar'ion",
          "Scorpia",
          "Chaos Elemental",
          "Chaos Fanatic",
          "Crazy archaeologist",
          "Revenants",
          "Elder Chaos Druids",
        ),
        nav("Wilderness bosses"),
        nav("Revenant Caves"),
        nav("Wilderness content"),
        nav("Blighted items"),
      ),
    ),
    cat(
      "all-clues",
      "All Treasure Trail rewards",
      any(
        flag("clog Clues section", (c) => c.clogSections.has("clues")),
        navNamed(/clue rewards$/),
      ),
    ),
    cat(
      "all-minigames",
      "All minigame rewards",
      flag("clog Minigames section", (c) => c.clogSections.has("minigames")),
    ),
    cat(
      "all-teleports",
      "All teleport items",
      any(nav("Teleportation items"), nav("Magic tablet", /^teleports/)),
    ),
    cat("all-food", "All food", any(option("Eat"), wcat("Food"))),
    cat("all-potions", "All potions", nav("Potions")),
    cat("all-seeds", "All seeds", any(nav("Seeds"), name(/ seed$/i))),
    cat(
      "all-jewellery",
      "All jewellery",
      any(nav("Rings"), nav("Amulets"), nav("Necklace"), nav("Bracelet"), slot("ring", "neck")),
    ),
    cat(
      "all-ammo",
      "All ammunition",
      any(slot("ammo"), nav("Arrow"), nav("Bolts"), DARTS, THROWN, CANNONBALLS),
    ),
    cat("all-runes", "All runes", any(nav("Runes"), name(/ rune$/i))),
    cat(
      "sailing",
      "Sailing",
      any(
        nav("Sailing resources"),
        nav("Shipbuilding"),
        nav("Ship combat"),
        nav("Sailing"),
        clog(
          "Sea Treasures",
          "Ocean Encounters",
          "Sailing Miscellaneous",
          "Boat Paints",
          "Barracuda Trials",
        ),
      ),
    ),
  ],
};

export const FACETS: GroupDef[] = [
  SLOTS,
  STYLES,
  ARMOUR_TYPES,
  TIERS,
  GEM_FAMILIES,
  WEAPON_TRAITS,
  SKILLS,
  FLAGS,
  ROLLUPS,
];
