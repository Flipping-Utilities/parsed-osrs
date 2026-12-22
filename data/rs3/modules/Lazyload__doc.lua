{{documentation}}
{{Helper module|name=Lazyload
|fname1=genLink(file, opts)
|ftype1=string, table
|fuse1=Generates a link to load a file on click.
* <code>file</code> is the file name to be loaded (without the ''File:'' but with file extension), for example ''Lazy Guard.png''
* <code>opts</code> (optional) a table of other options, those being:
** <code>disp</code> Text to display instead of ''Load File name.png''
** <code>alt</code> Custom alt text for the loaded image
** <code>class</code> Custom class to add to loaded image
** <code>size</code> A pixel size for the image. (Equivalent to <code><nowiki>[[Image.png|100px]]</nowiki></code>)
** <code>thumb</code> Use thumbnail style for the image, any value works. (Equivalent to <code><nowiki>[[Image.png|thumb]]</nowiki></code>)
JS and CSS are contained at [[MediaWiki:Gadget-lazyload-core.js]] and [[MediaWiki:Gadget-lazyload-core.css]] respectively.
|fname2=allLink(text)
|ftype2=string
|fuse2=Generates a link to load all images on a page. <code>text</code> is the text to display as the link (optional), default is ''Load all images''
JS and CSS are contained at [[MediaWiki:Gadget-lazyload-core.js]] and [[MediaWiki:Gadget-lazyload-core.css]] respectively.
|example=
<syntaxhighlight lang='lua'>
local lazyload = require( 'Module:Lazyload' )
mw.log( lazyload.genLink('Lazy Guard.png', {disp='Load image of a lazy guard', alt='lazy guards image', class='custom-class', size='100', thumb='t'}) ) --> '<span class="rsw-lazyload" data-file="/images/thumb/d/d9/Lazy_Guard.png/100px-Lazy_Guard.png?420a7?ll23" data-alt="lazy guards image" data-class="custom-class thumbimage">[[:File:Lazy Guard.png|Load image of a lazy guard]]</span>'
mw.log( lazyload.allLink('Load all these images') ) --> '<span class="rsw-lazyload-all">[[#|Load all these images]]</span>'
</syntaxhighlight>
}}