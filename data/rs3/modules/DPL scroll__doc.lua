{{Documentation}}
{{Helper module
|name = DPL scroll
|fname1 = <nowiki>_main{ total&nbsp;=&nbsp;[number|0], count&nbsp;=&nbsp;[number|500], offset&nbsp;=&nbsp;[number|0], query&nbsp;=&nbsp;[string/table|{}] }</nowiki>
|ftype1 = table
|fuse1 = Generates pagination for usage in DPL headers; see [[Template:Extension DPL scroll]] for template version. Table of attributes may include:
* <code>total</code> - The total number of results
* <code>count</code> - The number of results per page
* <code>offset</code> - The current offset
* <code>query</code> - Additional URL query to add; either:
** a table of param = value primitive pairs (both strings or numbers; don't nest tables) - the better option for when using this in another module
** a string of form param1=value1&value2=param2...etc - can (but doesn't need to) start with & or ?
Returns boolean, html where the boolean is true if there is more than one page, false otherwise, and a mw.html object of a span containing the html of the page links (or the empty string if one/no page).
}}