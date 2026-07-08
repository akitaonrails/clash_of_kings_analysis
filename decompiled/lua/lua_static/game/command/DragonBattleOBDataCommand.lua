local DragonBattleOBDataCommand = class("DragonBattleOBDataCommand", LuaCommandBase)

function DragonBattleOBDataCommand:create()
    local ret = DragonBattleOBDataCommand.new()
    ret:initWithName("battlefield.ob")
    return ret
end

function DragonBattleOBDataCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if type(tbl) == "boolean" then return tbl end
    require("game.dragonBattle.DragonBattleOBController").getInstance():parseData(tbl)
    
    return true
end

return DragonBattleOBDataCommand