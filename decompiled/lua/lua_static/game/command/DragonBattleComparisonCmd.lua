-------------------------------------------- DragonBattleComparisonCmd Start --------------------------------------------
local DragonBattleComparisonCmd = class("DragonBattleComparisonCmd", LuaCommandBase)
function DragonBattleComparisonCmd:create()
    local ret = DragonBattleComparisonCmd.new()
    ret:initWithName("dragon.battle.data.comparison")
    return ret
end


function DragonBattleComparisonCmd:handleReceive(dict)
    dump("DragonBattleComparisonCmd:handleReceive")
    local tbl, params = self:parseMsg(dict, true)
    dump("DragonBattleComparisonCmd:handleReceive | parse tbl=")
    if type(tbl) == "boolean" then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("dragon.battle.comparison.data", params)

    return true
end

return DragonBattleComparisonCmd
-------------------------------------------- DragonBattleComparisonCmd End --------------------------------------------