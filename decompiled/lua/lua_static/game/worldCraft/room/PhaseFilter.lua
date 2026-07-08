local PhaseFilter = class("PhaseFilter", Drequire("game.components.BaseFilter"))

function PhaseFilter:notifyView(data)
    local postData = {}
 
    if data.phase1 then
        postData.phase1 = data.value
    else
        postData.phase2 = data.value
    end

    local postKey = data.postKey
    local pDict = luaToDict(postData)
    CCSafeNotificationCenter:postNotification(postKey, pDict)
end

return PhaseFilter