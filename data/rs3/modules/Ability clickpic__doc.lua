{{Documentation}}
This module creates ability clickpics that can be used as simple visual lists of abilities. See invoking template at [[Template:Ability clickpic]].

This module has one main entry point, <code>p.main</code>, which expects a frame populated with a list of abilities as arguments. It strips the args, lowercases them, then checks to see if the abilities exist in the base [[Module:Abilities/data]] dataset, and then maps the matches to 30x30 frameless wiki pics with attached links.