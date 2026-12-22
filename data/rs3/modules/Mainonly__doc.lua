{{documentation}}
{{Helper module|name=Mainonly
|fname1=_main( arg )
|ftype1=Any value
|fuse1=If the module is invoked in the content namespace, it will return <code>arg</code>, otherwise, it will return an empty string.
|fname2=on_main()
|ftype2=N/A
|fuse2=Returns <code>true</code> if invoked in the content namespace, otherwise <code>false</code>
|example=
<syntaxhighlight lang='lua'>
local mainonly = require( 'Module:Mainonly' )

-- If used on an invoke coming from e.g. [[Weird gloop]]
mw.log( mainonly._main( 'some text' ) ) --> 'some text'
mw.log( mainonly.on_main() ) --> true

-- If used on an invoke coming from e.g. [[User:Weird gloop]] or [[Template:Weird gloop]]
mw.log( mainonly._main( 'some text' ) ) --> ''
mw.log( mainonly.on_main() ) --> false
</syntaxhighlight>
}}