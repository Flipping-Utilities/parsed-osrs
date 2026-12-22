{{Documentation}}

Provides the Slayer calculator modules with data about every monster that could be assigned as a Slayer task by any Slayer Master. For many monsters, this will include monster-specific requirements the user must fullfill before any Slayer Master will assign the monster as a task. (Note that some tasks have differing requirements based on the Slayer Master spoken to; for those, the requirements will be defined within those specific Slayer Masters' data modules.)<includeonly>

Refer to the [[/doc|doc page]] for the full documentation.</includeonly><noinclude>

==General outline==
This module directly returns a table and offers no exported functions.

The table is indexed using the monster's name, and the value is a table describing [[#Requirements|requirements]] and any visual data (such as an <code>icon</code>) used by the calculator when displaying a task for that monster. The majority of the complexity of this module's data will be found in certain monsters' <code>requirements</code> parameter as described below.

==Icon==
The <code>icon</code> value is forwarded to the calculator in order to embed the appropriate image within each task row. This value will be passed as-is; it is not validated (and as such will cause redlinks if image files don't exist).

==Requirements==
The <code>requirements</code> value should be carefully formed, as there are many different methods it can affect the logic used to determine whether or not a given user's data satisfies the task's requirements. These different methods are as follows:

===Top-level container===
Most monsters have at most single set of requirements, all of which must be met. In this case, <code>requirements</code> will be a table whose keys describe various components described below paired with values compared against the user's data. For example, this line of code would require a minimum Slayer level of 67 and the quest ''Ritual of the Mahjarrat'' to be completed:
<syntaxhighlight lang="lua">
        requirements = {Slayer=67, Quest="Ritual of the Mahjarrat"}
</syntaxhighlight>

However, some monsters may have multiple sets of requirements, only ''one'' of which need be satisified by the user's data in order for the task to be assigned. In this case, <code>requirements</code> will be a table of tables, where the inner-most tables will be repetitions of the above. For example, this snippet of code would require '''either''' the quest ''Desert Treasure'' '''or''' the quest ''What Lies Below'' to be completed:
<syntaxhighlight lang="lua">
        requirements = {
            {Quest="Desert Treasure"},
            {Quest="What Lies Below"}
        }
</syntaxhighlight>

===Skill level===
For a list of supported skills, see <code>function p.create_status</code> in the [[../../|parent module]].
====Minimum====
To define a minimum (inclusive) skill level, use the skill's name as the key and the integer level as the value. For example, this snippet of code would require level 10 Slayer or higher and level 20 Magic or higher:
<syntaxhighlight lang="lua">
        requirements = {Slayer=10, Magic=20}
</syntaxhighlight>
====Maximum====
To define a maximum (exclusive) skill level, do the same as above... except negate the value (read the minus sign as "below", e.g. "Slayer below (level) 10"). For example, this snippet of code would require level 9 Slayer or '''lower''':
<syntaxhighlight lang="lua">
        requirements = {Slayer=-10}
</syntaxhighlight>

===Quests===
For a list of supported quests, see <code>local QUEST_IDS</code> in the [[../../|parent module]].

A single request can be required to be completed as follows:
<syntaxhighlight lang="lua">
        requirements = {Quest="Regicide"}
</syntaxhighlight>

To require multiple requests to '''all''' be completed, change the value assigned to the <code>"Quest"</code> key to be a table of quest names:
<syntaxhighlight lang="lua">
        requirements = {Quest={"Regicide", "One of a Kind", "Royal Trouble", "Cabin Fever"}}
</syntaxhighlight>

===Unlocks===
For a list of supported unlocks, see <code>local UNLOCK_IDS</code> in the [[../../|parent module]].

A single unlock can be required as follows:
<syntaxhighlight lang="lua">
        requirements = {Unlock="Completed Karamja Hard Tasks"}
</syntaxhighlight>

===Others===
For a list of supported other flags, see <code>local OTHER_IDS</code> in the [[../../|parent module]].

====Free to Play====
A free-to-play user can be required as follows:
<syntaxhighlight lang="lua">
        requirements = {Other="Free to Play"}
</syntaxhighlight>

===Slayer Master-specific requirements===
As previously stated, requirements defined in this module are monster-specific — they will be used regardless of which Slayer Master is being used in the calculator. However, some tasks have requirements that are specific to the Slayer Master assigining them.

This use case is supported via the same <code>requirements</code> parameter described above appearing in the task data contained within the Slayer Master data modules. Any task in a Slayer Master's data module that contains a <code>requirements</code> table (even an empty one) will override that monster's requirements table found in this module. Refer to the [[../../doc#Data modules|Data modules]] section of the parent module's docs for a list of links to the various Slayer Master data modules.
</noinclude>