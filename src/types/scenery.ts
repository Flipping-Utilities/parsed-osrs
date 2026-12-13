export interface Scenery {
  // Primary (first) object ID
  id: number;
  // All object IDs for this variant (some variants list several comma-separated)
  ids: number[];
  /**
   * Only present (as `true`) when every infobox id of this version is `hist`-prefixed on the
   * wiki (then `id`/`ids` hold those historical ids, which Jagex may have reused).
   */
  historical?: boolean;
  /**
   * `hist`-prefixed ids of a version that also lists current ids. Those current ids stay in
   * `id`/`ids`; the historical ones are only listed here.
   */
  historicalIds?: number[];
  name: string;
  aliases: string[];
  members: boolean | null;
  quest: string;
  location: string;
  options: string[];
  examine: string;
}
