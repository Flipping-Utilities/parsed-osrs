{{documentation}}
{{Helper module|name=Addcommas
|fname1=_add( num )
|ftype1=number/string
|fuse1=Returns a string with <code>num</code> formatted with commas. Also works on ranges of numbers; e.g. <code>'10000-100000'</code> -> <code>'10,000-100,000'</code>
|fname2=_strip( num )
|ftype2=string
|fuse2=Returns a string with all commas removed from <code>num</code>.
|example=
<syntaxhighlight lang='lua'>
local commas = require('Module:Addcommas')
mw.log(commas._add(100000)) --> '100,000'
mw.log(commas._strip('100,000')) --> '100000'
</syntaxhighlight>
}}
<includeonly>[[pt:Módulo:Addcommas]]</includeonly>