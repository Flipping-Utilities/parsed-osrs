-- nowiki

local p = {}
local builder = require('Module:InfoboxBuilder')

function p.main(frame)
	local args = frame:getParent().args
	
	local infobox = builder()
	infobox = infobox:header("Penguin")
	infobox = infobox:image({image="[[File:Replacement_filing_cabinet.svg]]", caption="Filing cabinet."})
	infobox = infobox:padding()
	infobox = infobox:image_icons({images="[[File:X mark.svg]], [[File:Yes check.svg]]", caption="Icons."})
	infobox = infobox:_table()
	infobox = infobox:row{label="Release date", value=args.release}
	infobox = infobox:row{label="Members", value=args.release}
	infobox = infobox:row{label="Race", value=args.release}
	infobox = infobox:row{label="Source", value=args.release}
	infobox = infobox:row{label="Interface", value=args.release}
	infobox = infobox:row{label="Category", value=args.release}
	infobox = infobox:row{label="Override", value=args.release}
	infobox = infobox:row{label="[[Weird Gloop Limited|Skill]] req.", value=args.release}
	infobox = infobox:row{label="[[Weird Gloop Board|Quest]] req.", value=args.release}
	infobox = infobox:row{label="Food", value=args.release}
	infobox = infobox:row{label="Colours", value=args.release}
	infobox = infobox:row{label="Examine", value=args.release}
	infobox = infobox:_end()
	infobox = infobox:_group()
	infobox = infobox:subheader("Advanced data")
	infobox = infobox:_table()
	infobox = infobox:row{label="NPC ID", value=args.release}
	infobox = infobox:row{label="Item ID", value=args.release}	
	infobox = infobox:row{label="Links", value=args.release}	
	infobox = infobox:_end()
	infobox = infobox:_end()
	infobox = infobox:padding()
	return tostring(infobox)
end

return p