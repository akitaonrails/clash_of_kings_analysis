local EquipmentRankCmd = class("EquipmentRankCmd", LuaCommandBase)

function EquipmentRankCmd:create(rankType, pageNo)
    local ret = EquipmentRankCmd.new()
    ret:initWithName("equipPowerRank.getRanking")
    -- 1 本国排行 2 全服排行
    ret:putParam("rankType", CCInteger:create(tonumber(rankType)))
    -- 分页的页号 从 0 开始
    ret:putParam("pageNo", CCInteger:create(tonumber(pageNo)))

    return ret
end

function EquipmentRankCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= self.name then
        return false
    end

    local params = dict:objectForKey("params")
    if params == nil then
        return true
    end

    if params:objectForKey("errorCode") ~= nil then
        local errorCode = params:valueForKey("errorCode"):getCString()
        CCCommonUtilsForLua:call("flyText", getLang(errorCode))
        CCSafeNotificationCenter:call("postNotification", "EQUIPENT_RANK_DATA_FAIL", params)
        return true
    end

    CCSafeNotificationCenter:call("postNotification", "EQUIPENT_RANK_DATA_SUCCESS", params)
    return true
end

return EquipmentRankCmd