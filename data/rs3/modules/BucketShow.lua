local p = {}

local yesno = require('Module:Yesno')

function p.main(frame)
	local args = frame:getParent().args
	local bucket_name = string.lower(mw.text.trim(args[1] or ''))
	local select_field = mw.text.trim(args[2] or '')
	local raw = yesno(args.raw)
	
	local b = bucket(bucket_name)
		.select(select_field)
		.limit(1)
	
	for k, v in pairs(args) do
		if k ~= 1 and k ~= 2 and k ~= 'raw' then
			b.where(k, v)
		end
	end
	
	local data = b.run()
	
	if data[1] and data[1][select_field] then
		data = data[1][select_field]
		
		if type(data) == 'table' then
			data = data[1]
		end
		
		return data
	end
	
	local error_msg = string.format("BucketShow did not find the requested value. %s.%s", bucket_name, select_field)
	mw.log(error_msg)
	mw.logObject(args, 'failed BucketShow args:')
	
	if not raw then
		return "[[Category:Pages with a failed BucketShow lookup]]"
	else
		return nil
	end
end

return p