-- 瞭望塔军情设置协议
local WatchTowerSettingCmd = class("WatchTowerSettingCmd", LuaCommandBase)

function WatchTowerSettingCmd:create(params)
    local ret = WatchTowerSettingCmd.new()
    ret:initWithName("enemyNotice.confirm")
    ret:putParam("player", CCBool:create(params.player == 1))
    ret:putParam("activity", CCBool:create(params.activity == 1))
    if params.player == 1 then
        ret:putParam("soldierNum", CCInteger:create(params.soldierNum))
        ret:putParam("castleLv", CCInteger:create(params.castleLv))
    end
    ret:putParam("itemId", CCInteger:create(params.itemId))
    return ret
end

function WatchTowerSettingCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    EnemyInfoController:call("updateEnemyNotice", params)
    CCSafeNotificationCenter:postNotification("enemy_info_list_change")
    CCSafeNotificationCenter:postNotification("enemy_info_change")
    return true
end

return WatchTowerSettingCmd