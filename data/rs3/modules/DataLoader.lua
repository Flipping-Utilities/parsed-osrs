local p = {}

function p.loadData(name)
    local title = mw.title.new(name)
    if not title.exists then
    	return mw.loadJsonData(name .. ".json")
    end
    if title.contentModel == "Scribunto" then
        return mw.loadData(name)
    elseif title.contentModel == "json" then
        return mw.loadJsonData(name)
    end
end

return p