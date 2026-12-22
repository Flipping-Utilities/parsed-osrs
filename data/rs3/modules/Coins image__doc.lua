{{documentation}}
{{Helper module
|name=Coins image
|fname1=( num )
|ftype1=number/string
|fuse1=Returns a string with the correct coins image name for the absolute value of <code>num</code>. If <code>num</code> is a comma separated string, the highest value in the list will be used for the image.
|example=
<syntaxhighlight lang='lua'>
local coinsImage = require( 'Module:Coins image' )
mw.log( coinsImage( 300 ) ) --> 'Coins_250.png'
mw.log( coinsImage( -300 ) ) --> 'Coins_250.png'
mw.log( coinsImage( '10, 300, 1000' ) ) --> 'Coins_1000.png'
</syntaxhighlight>
}}