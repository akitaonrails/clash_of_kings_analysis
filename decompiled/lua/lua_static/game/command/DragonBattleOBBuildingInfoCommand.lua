-- 巨龙OB战场建筑详情命令
local DragonBattleOBBuildingInfoCommand = class("DragonBattleOBBuildingInfoCommand", LuaCommandBase)

function DragonBattleOBBuildingInfoCommand:create(pointId)
    local ret = DragonBattleOBBuildingInfoCommand.new()
    ret:initWithName("dragon.battle.building.info")
    ret:putParam("pointId", CCInteger:create(pointId))
    return ret
end

function DragonBattleOBBuildingInfoCommand:handleReceive(dict)
    local data, params = self:parseMsg(dict, true)
    if type(data) == "boolean" then return tbl end
    
    CCSafeNotificationCenter:postNotification("MsgDragonBattleOBBuildingInfoCommand", params)
    return true
end

return DragonBattleOBBuildingInfoCommand