local MaxPropertyRankCmd = class("TreasureGoldOpenCmd", LuaCommandBase)

function MaxPropertyRankCmd:create(rankType)
    local ret = MaxPropertyRankCmd.new()
    ret:initWithName("attributeRank.info")
    ret:putParam("rankType", CCInteger:create(tonumber(rankType)))

    return ret
end

function MaxPropertyRankCmd:handleReceive(dict)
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
        CCSafeNotificationCenter:call("postNotification", "RANK_DATA_FAIL", params)
        return true
    end

    CCSafeNotificationCenter:call("postNotification", "RANK_DATA_SUCCESS", params)
    return true
end

return MaxPropertyRankCmd