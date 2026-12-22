{{documentation}}

This module provides an interface to create maintenance templates, mainly themed around the [[Road to Restoration]] (see [[rs:road to Restoration projects]].

The main text of the templates, plus the image in messagebox templates, is defined in the #invoke - only the reason (unnamed param 1) is taken from the actual usage on a page.

The usage is logged to [[bucket:maintenance templates]].

==msgbox==
{{R2Rbox/combat|this is an example of a msgbox template}}
This defines a wide messagebox, suitable for the top of a page or section.

Parameters:
* <code>template</code> - the name of the template. Use the name as a string, not <code><nowiki>{{PAGENAME}}</nowiki></code> or similar (you can use <code><nowiki>{{subst:PAGENAME}}</nowiki></code>).
* <code>image</code> - image placed in the left cell of the template. This should exclude 'File:' but include the file extension. It is automatically resized to within 30x30px.
* <code>text</code> - the text placed in the header of the template. This is automatically bolded, and can include links or whatever else.

Example
<pre>{{#invoke:R2R flags|msgbox|template=R2Rbox/combat|image=Slice.png|text=Due to the [[Combat Style Modernisation]] update (March 2026), this {{#if:{{{sect|}}}|section|article}} may be outdated.}}</pre>

==inline==

This defines a supertext message, suitable for placing after a statement: {{R2R/combat|this is an example of an inline template}}

Parameters:
* <code>template</code> - the name of the template. Use the name as a string, not <code><nowiki>{{PAGENAME}}</nowiki></code> or similar (you can use <code><nowiki>{{subst:PAGENAME}}</nowiki></code>).
* <code>text</code> - the text visible on the page as the marker, placed inside square brackets. This should avoid images and links.
* <code>titleintro</code> - If present, the text here will be placed before the reason, separated by a space. This will be placed in a title attribute, and then moved into a [[MediaWiki:Gadget-hover.js|popper element]]; it should avoid links and images.

Example
<pre>{{#invoke:R2R flags|inline|template=R2R/combat|text=needs update|titleintro=Due to the Combat Style Modernisation update (March 2026), this may need updating because:}}</pre>