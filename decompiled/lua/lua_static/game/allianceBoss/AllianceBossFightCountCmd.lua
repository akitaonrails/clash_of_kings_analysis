local AllianceBossFightCountCmd = class("AllianceBossFightCountCmd", LuaCommandBase)
function AllianceBossFightCountCmd.create()
    local ret = AllianceBossFightCountCmd.new()
    ret:initWithName("allianceBoss.enter")
    return ret
end

function AllianceBossFightCountCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("refresh.allianceBoss.fightCount", params)
    return true
end

return AllianceBossFightCountCmd