{{documentation}}
{{Incomplete|Needs 110 mining and 110 woodcutting updates.}}

Generates a table showing actions needed to reach a specific ''item'' level. Used for augmented tools. Exposes:

* <code>p.skillingXPToRawAugmentXP</code>
** Returns the raw XP gained for a certain skilling xp amount. Also adds in the effects of the [[enlightened]] perk. Note that the value returned is 1000x the visible item xp.
* <code>p.getActions</code>
** Calculates the actions required to get a certain augmented level based on an amount of skilling xp.
* <code>p.getData</code>
** Wrapper function for skills.
* <code>p.adjustSkillingXP</code>
** Used to account for different bonuses.
* <code>p.plink</code>
** Local instance of [[Module:Plink]]
* <code>p.getEffectiveSkillingXP</code>
* <code>p.showSkill</code>
** Generates a table for display.
* <code>p.bonuses</code>
** Manages aquarium, crystallise, and prayer bonuses.
* <code>p.main</code>
** Primary entry point into the module. Receives args for skill, level, multiplier, and xp divider, which is used to convey bonuses.