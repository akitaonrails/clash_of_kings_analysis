local AllianceCommandHelper = class("AllianceCommandHelper")

local allianceBuildData = class("allianceBuildData", LuaCommandBase)

function allianceBuildData:create()
    local ret = allianceBuildData.new()
    ret:initWithName("territory.check")
    return ret
end

function allianceBuildData:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    CCSafeNotificationCenter:postNotification("al.territory.data.back", params)
    return true
end

function AllianceCommandHelper.requestAllianceBuilding()
    local cmd = allianceBuildData:create()
    cmd:send()
end

return AllianceCommandHelper