{{Documentation}}

This module provides methods to work with or display XP values gained from either lamp- or star-type reward items. Originally separate from [[Module:Star]], this module now contains all of the logic and XP lookup table for both items.<includeonly> See the [[/doc|full documentation]] for more information.</includeonly>
<noinclude><!-- Hidden for /doc page only so as not to clutter the parent page -->
==Variables==
===lamp_xps table===
This table of XP values indexed by skill level was provided by a JMod. '''Please ensure the accuracy of your data before modifying values in this table.'''

The table lists XP values given by a "small" lamp. The XP for a star is calculated by increasing a given level's lamp XP by 20% (floored to the nearest tenth decimal place).

===Multipliers===
This table gives synonyms for determining the XP value of a star or lamp of any size. Its keys are assumed to be in uppercase and allow more readable and symbolic identifiers to be used in template invocations, e.g. <code>|multiplier=large</code>.

==Frame functions==
These outward-facing functions are meant to be invoked from templates and thus expect a [[mw:Extension:Scribunto/Lua reference manual#Frame object|Frame object]] as the sole parameter. For the intra-module equivalents, an underscore is prepended.

===main===
{{Main|#_main}}

===level_to_xp===
{{Main|#_level_to_xp}}

===xp_to_level===
{{Main|#_xp_to_level}}

==Module functions==
These intra-module functions are meant to be invoked by other modules via <code>require()</code>.

===_main===
Builds and returns a wikitable (with a customisable number of columns) containing XP values for all levels of a given size of either a star or a lamp.
====Arguments====
* <code>args</code> - A table of named arguments (see next section)
* <code>is_star</code> - A truthy value if requesting XP for a star, else a lamp's XP will be returned
====Named arguments====
* <code>args.cols</code> - An integer that specifies the number of columns in the table
* <code>args.multiplier</code> - Either a number or a string (case insensitive) equal to one of the keys of the global <code>multipliers</code> table

===_level_to_xp===
This function returns the XP (as a number) gained at a given level and multiplier for either a star or a lamp. The XP value is appropriately floored to mimic the integer-based calculations performed in-game.
====Arguments====
* <code>level</code> - An integer between 1 and 120 that specifies the desired level
* <code>multiplier</code> - Either a number or a string (case insensitive) equal to one of the keys of the global <code>multipliers</code> table
* <code>is_star</code> - A truthy value if requesting XP for a star, else a lamp's XP will be returned

===_xp_to_level===
This function returns the level (as a number) required to gain the provided amount of XP for either a star or a lamp.
====Arguments====
* <code>xp</code> - A number giving the desired amount of XP
* <code>multiplier</code> - Either a number or a string (case insensitive) equal to one of the keys of the global <code>multipliers</code> table
* <code>overflow</code> - Optional (defaults to true), a truthy value if the calculations should consider lamps/stars that would provide more than the requested XP
* <code>is_star</code> - A truthy value if requesting XP for a star, else a lamp's XP will be returned

[[pt:Módulo:Lâmpada/doc]]
</noinclude><includeonly>[[pt:Módulo:Lâmpada]]</includeonly>