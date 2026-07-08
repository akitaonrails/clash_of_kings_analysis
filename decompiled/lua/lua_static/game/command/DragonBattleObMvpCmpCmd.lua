-------------------------------------------- DragonBattleObMvpCmpCmd Start --------------------------------------------
local DragonBattleObMvpCmpCmd = class("DragonBattleObMvpCmpCmd", LuaCommandBase)
function DragonBattleObMvpCmpCmd:create()
    local ret = DragonBattleObMvpCmpCmd.new()
    ret:initWithName("dragon.battle.data.mvp")
    return ret
end


function DragonBattleObMvpCmpCmd:handleReceive(dict)
    dump("DragonBattleObMvpCmpCmd:handleReceive")
    local tbl, params = self:parseMsg(dict, true)
    dump("DragonBattleObMvpCmpCmd:handleReceive | parse tbl=")
    if type(tbl) == "boolean" then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("dragon.battle.data.mvp", params)

    return true
end

return DragonBattleObMvpCmpCmd
-------------------------------------------- DragonBattleObMvpCmpCmd End --------------------------------------------