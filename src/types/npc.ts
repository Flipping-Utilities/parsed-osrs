import { MapPoint } from "./location";

export interface NPC {
  id: number;
  /**
   * Only present (as `true`) when every infobox id of this version is `hist`-prefixed on the
   * wiki: the id belonged to a removed version and may since have been reused by Jagex.
   * `id` still holds the numeric value.
   */
  historical?: boolean;
  name: string;
  aliases: string[];
  members: boolean;
  race: string;
  location: string;
  quest: string;
  gender: string;
  options: string[];
  examine: string;
  leagueRegion?: string;
  position?: MapPoint;
}
