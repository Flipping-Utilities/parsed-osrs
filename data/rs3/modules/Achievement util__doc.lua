{{Documentation}}
<!-- Based on output of [[wikia:w:c:Dev:Global Lua Modules/Docbunto|Docbunto]] -->
Helper module for working with achievements.

Based on common code of [[Module:Achievements]] and [[Module:Achievement description]].

== Documentation ==
=== Package items ===
; <code>achUtil.toUnlinkedPage(link)</code> ([[mw:Special:MyLanguage/Extension:Scribunto/Lua reference manual#function|function]])
: Returns the target page of the wikilink.
: '''Parameter''': <code>link</code> the wikilink to get the target page of. ([[mw:Special:MyLanguage/Extension:Scribunto/Lua reference manual#string|string]])
: '''Returns''': the target page of the wikilink. ([[mw:Special:MyLanguage/Extension:Scribunto/Lua reference manual#string|string]])
; <code>achUtil.parseRomanNumeral(num)</code> ([[mw:Special:MyLanguage/Extension:Scribunto/Lua reference manual#function|function]])
: Parses the roman numeral into a Lua number.
: '''Parameter''': <code>num</code> the roman numeral value. ([[mw:Special:MyLanguage/Extension:Scribunto/Lua reference manual#string|string]])
: '''Returns''': the parsed number value. ([[mw:Special:MyLanguage/Extension:Scribunto/Lua reference manual#number|number]])
; <code>achUtil.toSortKey(name)</code> ([[mw:Special:MyLanguage/Extension:Scribunto/Lua reference manual#function|function]])
: Returns the sort key for the achievement name.
: '''Parameter''': <code>name</code> the achievement name. ([[mw:Special:MyLanguage/Extension:Scribunto/Lua reference manual#string|string]])
: '''Returns''':
:* the sort key, with any trailing roman numerals replaced with a decimal number. ([[mw:Special:MyLanguage/Extension:Scribunto/Lua reference manual#string|string]])
:* the start position of the trailing roman numeral, if any. ([[mw:Special:MyLanguage/Extension:Scribunto/Lua reference manual#number|number]]|[[mw:Special:MyLanguage/Extension:Scribunto/Lua reference manual#nil|nil]])
<includeonly>
[[Category:Helper modules]]
</includeonly>