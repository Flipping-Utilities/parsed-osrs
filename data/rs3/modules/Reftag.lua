--[[
-- This module exists as a helper for using references
   formerly a substitute for frame:extensionTag(), which is not in Wikia's Scribunto library, but is now available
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
--]]
return function(...)
	local ref_attr = ...
	local opts = {}
	local content
	if ref_attr.name then
		opts.name = ref_attr.name
	end
	if ref_attr.group then
		opts.group = ref_attr.group
	end
	if ref_attr.text then
		content = ref_attr.text
	end
	return mw.getCurrentFrame():extensionTag{ name='ref', content = content, args = opts }
end