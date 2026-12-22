export interface EquipmentStats {
  attackStab: number;
  attackSlash: number;
  attackCrush: number;
  attackMagic: number;
  attackRanged: number;

  defendStab: number;
  defendSlash: number;
  defendCrush: number;
  defendMagic: number;
  defendRanged: number;

  strength: number;
  rangedStrength: number;
  magicDamage: number;
  prayer: number;
  slot: string;
  speed: number;
  attackRange: number;
  combatStyle: string;
}

export interface Item {
  // The item id
  id: number;
  /**
   * Only present (as `true`) when every infobox id of this version is `hist`-prefixed on the
   * wiki: the id belonged to a removed version and may since have been reused by Jagex.
   * `id` still holds the numeric value.
   */
  historical?: boolean;
  // Item name. Can be missing at runtime (infoboxes without name/gemwname);
  // still typed required until getItemByName / the RS3 items extractor handle it.
  name: string;
  // Image url
  image?: string | string[];
  // List of alternative names for this item, from the redirected pages
  aliases?: string[];
  // Examine text (absent when the infobox has none)
  examine?: string;
  // Can this item be traded between players
  isTradeable: boolean;
  // Is this item listed on the GE
  isOnGrandExchange: boolean;
  // Listed only on the Deadman Mode GE (wiki "exchange = dmm"); isOnGrandExchange is then false
  isOnDmmGrandExchange?: true;
  // Is this item members, f2p or unknown
  isMembers: boolean | null;
  // Items directly related to this item: Charged variants, potion doses
  relatedItems: number[];
  // Can this item stacked
  isStackable: boolean;
  // Can this item be equiped
  isEquipable: boolean;
  // Equipment combat stats, if equipable with bonuses
  equipmentStats?: EquipmentStats;
  // OSRS Cost: used to compute the other values such as alch
  value: number;
  // Can this item be high alched
  isAlchable: boolean;
  // Quest this item is associated with
  quest: string;
  // Can this item be eaten
  isEdible: boolean;
  // Can this item be stored in the bank (defaults to true when absent)
  isBankable: boolean;
  // Can this item be noted
  isNoteable: boolean;
  // Whether noted versions stack in the bank (defaults to true when absent)
  stacksInBank: boolean;
  // Is this a placeholder item on the GE
  isPlaceholder: boolean;
  // Options available when worn (for equipable items)
  wornOptions: string[];
  // Available left click options
  options: string[];
  // Respawn time in game ticks, 0 if not applicable
  respawnTime: number;
  // GE name override, if different from the wiki page name
  geName: string;
  // Can this item be dropped, or does it have a special action like "Destroy"
  drop?: string;
  // Weight when carried
  weight: number | null;
  // GE Buy limit
  limit: number;

  // Not a removed or seasonal item
  isInMainGame: boolean | null;
}

export interface ItemSpawn {
  id: number;
  name: string;
  quantity: number;
  x: number;
  y: number;
  plane: number;
  location: string;
  members: boolean;
}
