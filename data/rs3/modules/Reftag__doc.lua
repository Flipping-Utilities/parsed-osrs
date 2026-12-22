{{documentation}}
This module exists as a helper for using references. It was formerly a substitute for <code>frame:extensionTag()</code>, which is not in Wikia's Scribunto library, but is now available to us.
{{Helper module
|name=Reftag
|fname1={attr}
|ftype1=<code>table</code>
|fuse1=Table of attributes may include:
* <code>name</code> - A defined name for the ref
* <code>group</code> - A defined group for the ref
* <code>text</code> - The text inside the ref tags
* <code>selfClosing</code> - <code>true</code> or <code>false</code>; whether or not the tag will close itself
}}