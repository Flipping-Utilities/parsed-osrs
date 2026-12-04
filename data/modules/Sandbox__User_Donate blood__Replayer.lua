-- Package
local p = {}

function p.replay(frame)
    local replayData = frame:getParent().args[1]

    local parentDiv = mw.html.create("div")
    parentDiv:addClass("replayer")
             :attr("data-replay", mw.text.unstrip(replayData))

    return parentDiv
end

return p