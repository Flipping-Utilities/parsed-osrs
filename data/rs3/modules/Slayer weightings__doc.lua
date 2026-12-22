{{Documentation}}
Loads and parses the slayer master and monster data used for the Slayer calculator at [[User:Shaunypwns/SlayerCalcTest]]. The processing includes comparing the player's stats, quests, unlocks, etc. against a set of requirements for each monster or slayer master-specific task. Returned to the calculator is the set of tasks applicable to the user as well as those tasks' individual weightings.<includeonly>

Refer to the [[/doc|doc page]] for the full documentation.</includeonly><noinclude>

==Maintenance tasks==
Although monster and slayer master data is stored in other modules, this module does contain some tables of data. Specifically, the names of <code>Unlocks</code>, <code>Quests</code>, and <code>Other</code> keys used in the <code>requirements</code> tables are stored near the top of the module; additions/renames/removals of these keys should originate here before being replicated throughout the other data modules.

At this time, the names of these elements are used as keys in the tables, and the integer values assigned to them are unused.

==Typical usage pattern==
The following snippet is adapted from the source of [[Module:Slayer weight calculator]] as it shows the flow of calling some of the various functions exported by this module:

<syntaxhighlight lang="lua">
local status = p.create_status(stats, quests, unlocks, other, blocks)
local masterTable = p.get_table(args.master)
local effectiveTable, unavailableTable = p.get_effective_table(masterTable, status, true)
</syntaxhighlight>

* <code>status</code> is a state-like table that describes the skill levels, quests completed, etc. of the player using the calculator
* <code>masterTable</code> is a table representing the tasks assigned by the selected Slayer Master
* <code>effectiveTable</code> is a table representing the available tasks (and their weightings) that the user could be assigned (meets requirements)
* <code>unavailableTable</code> is a table representing the tasks the Slayer Master has available but will not assign to the user (doesn't meet requirements)

==Data modules==
* Monster data is stored in [[../MonsterData|MonsterData]]
* Slayer Master data is stored in individual modules, one per master:
{{#dpl:
 | namespace = {{NAMESPACE}}
 | titlematch = {{BASEPAGENAME}}/%
 | nottitlematch = %/doc¦%/MonsterData
 | noresultsheader = None?!
 | replaceintitle = @^{{BASEPAGENAME}}/@,
 | format = ,** [[%PAGE%|%TITLE%]]\n,,
}}
==Requirements==
See the [[../MonsterData/doc|MonsterData docs]] for more information; all of this module's requirements-parsing logic and capabilities are described in that documentation.
</noinclude>