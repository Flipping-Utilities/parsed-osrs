local p = {}

function p.main(frame)
	return mw.dumpObject(frame:getParent().args)
end

return p