export interface ShopItem {
  itemId: number;
  baseQuantity: number;
  // Number of ticks between each stock, or 0.6s * this number
  restockTime: number;
  // Per-item price the shop pays the player (StoreLine `buy=`), when explicitly specified
  buyPrice?: number;
  // Per-item price the shop charges the player (StoreLine `sell=`), when explicitly specified
  sellPrice?: number;
  // Per-item cost when explicitly specified
  cost?: number;
  // Whether the item is traded on the Grand Exchange (when specified)
  isOnGrandExchange?: boolean;
}

export interface Shop {
  name: string;
  pageId: number;
  // % value of the item of which the shops sells the items
  sellPercent: number;
  // % value of the item of which the shops buys the items
  buyPercent: number;
  // When selling multiple item, each item will decrease the buy percent by this much
  buyChangePercent: number;
  // Where the shop is located
  location: string;
  // NPC(s) that own the shop
  owner: string;
  // Members-only access (null when unspecified)
  isMembers: boolean | null;
  // Currency used by the shop (e.g. "Coins", "Tokkul"); empty when default
  currency: string;
  // Shop type categorization (e.g. "General store", "Specialty")
  specialty: string;
  inventory: ShopItem[];
  // Alternate tabs of the stock table (e.g. "Karamja gloves", "Ironman"): same shop, different prices/stock.
  // Only present when the page has a <tabber> with more than one stock tab; `inventory` holds the first tab.
  variants?: ShopVariant[];
}

export interface ShopVariant {
  // Tab label, or the table's `namenotes` when there is no label
  name: string;
  sellPercent: number;
  buyPercent: number;
  buyChangePercent: number;
  currency: string;
  inventory: ShopItem[];
}
