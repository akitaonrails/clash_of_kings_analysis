-- 巨龙OB队列信息协议
local DragonBattleOBMarchDataCommand = class("DragonBattleOBMarchDataCommand", LuaCommandBase)

function DragonBattleOBMarchDataCommand:create(uuid)
    local ret = DragonBattleOBMarchDataCommand.new()
    ret:initWithName("battlefield.ob.march.info")
    ret:putParam("uuid", CCString:create(uuid))
    return ret
end

function DragonBattleOBMarchDataCommand:handleReceive(dict)
    local data, params = self:parseMsg(dict, true)
    if type(data) == "boolean" then return tbl end
    
    require("game.dragonBattle.DragonBattleOBController").getInstance():refreshMarch(data)
    
    return true
end

return DragonBattleOBMarchDataCommand