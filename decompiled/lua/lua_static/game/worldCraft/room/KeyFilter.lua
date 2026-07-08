local KeyFilter = class("KeyFilter", Drequire("game.components.BaseFilter"))

function KeyFilter:notifyView(data)
    local postData = {}
    postData.access = data.value

    local postKey = data.postKey
    local pDict = luaToDict(postData)
    CCSafeNotificationCenter:postNotification(postKey, pDict)
end

return KeyFilter