local ModeFilter = class("ModeFilter", Drequire("game.components.BaseFilter"))

function ModeFilter:notifyView(data)
    local postKey = data.postKey
    local pDict = luaToDict(data)
    CCSafeNotificationCenter:postNotification(postKey, pDict)
end

return ModeFilter