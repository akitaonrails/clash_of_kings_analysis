local TMaxFilter = class("TMaxFilter", Drequire("game.components.BaseFilter"))

function TMaxFilter:notifyView(data)
    local postKey = data.postKey
    local pDict = luaToDict(data)
    CCSafeNotificationCenter:postNotification(postKey, pDict)
end

return TMaxFilter