{{Documentation}}
{{Helper module
|name = Experience

|fname1 = <nowiki>_xp_at_level(level, [isElite|false])</nowiki>
|ftype1 = number, boolean
|fuse1 = Returns lowest needed XP to have required level.

|fname2 = <nowiki>_xp_at_level_unr(level, [isElite|false])</nowiki>
|ftype2 = number, boolean
|fuse2 = Same as above, but with the 120/150 level cap removed.

|fname3 = <nowiki>_max_xp_at_level(level, [isElite|false])</nowiki>
|ftype3 = number, boolean
|fuse3 = The maximum amount of experience you can have at a given level.

|fname4 = <nowiki>_level_at_xp(xp, [isElite|false])</nowiki>
|ftype4 = number/string, boolean
|fuse4 = What level you have when at a given xp.

|fname5 = <nowiki>_level_at_xp_unr(xp, [isElite|false])</nowiki>
|ftype5 = number/string, boolean
|fuse5 = Same as above, but with the 120/150 level cap removed.

|fname6 = <nowiki>_xp_to_level(xp, target, [isElite|false])</nowiki>
|ftype6 = number/string, number, boolean
|fuse6 = Experience needed to obtain a level from a given amount of xp. If current xp is greater than target, returns 0.

|fname7 = <nowiki>_level_to_level(level1, level2, [isElite|false])</nowiki>
|ftype7 = number, number, boolean
|fuse7 = Experience between two levels; will always return absolute value.

|fname8 = <nowiki>_level_to_level_unr(level1, level2, [isElite|false])</nowiki>
|ftype8 = number, number, boolean
|fuse8 = Same as above, but with the 120/150 level cap removed.

}}