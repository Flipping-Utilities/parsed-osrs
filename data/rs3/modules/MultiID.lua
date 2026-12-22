local yn = require('Module:Yesno')
local p = {}

function p.main(frame)
	return p._main(frame:getParent().args)
end

function p._main(args)
	local cat = '[[Category:Needs ID]]'
	if args.cat then
		if args.cat == 'n' then
			cat = ''
		else
			cat = string.format('[[Category:%s]]', args.cat)
		end
	end
	local property = mw.text.trim(args[1])
	local ids = args[2] or ""
	if ids:lower() == 'no' and not yn(args.nono) then
		return ''
	end
	
	if not (type(ids) == 'string' and ids:match('^[ 0-9,.]+$')) then
		return cat
	end
	
	local _ids = mw.text.split(mw.text.trim(ids), '%s*,%s*')
	
	-- Populate the three main buckets needed for Special:Lookup to funciton
	local bucket_name = property:lower():gsub(' ', '_')
	if bucket_name == 'npc_id' or bucket_name == 'object_id' or bucket_name == 'item_id' then
		bucket(bucket_name).put({id = _ids})
	else
		error("MultiID type not supported.")
	end

	return ''
end

return p