local yesno=require('Module:Yesno')
local imagetypes = {
	-- specific type = broad type
	inventory='item',
	dii='item',
	equipped='item',
	npc='npc',
	chathead='npc',
	scenery='scenery',
	sprite='sprite',
	model='model',
	music='music',
	texture='texture',
	spotanim='spotanim',
	sound='sound',
}
local p = {}

function p.main(frame)
	local args = frame:getParent().args
	local bucket_name = 'file_ids'
	local imgtype = mw.text.trim(string.lower(args.type or ''))
	if not imagetypes[imgtype] then
		error('invalid image type provided')
	end
	local broadtype = imagetypes[imgtype]
	out_args = {}
	local ids = {}
	for i in mw.text.gsplit(args.id, ',') do
		table.insert(ids, mw.text.trim(i))
	end
	local hist = yesno(args.historical or false,false)
	local put = {id=ids, historical=hist, type=imgtype, broadtype=broadtype}
	mw.logObject(put)
	bucket(bucket_name).put(put)
end

return p