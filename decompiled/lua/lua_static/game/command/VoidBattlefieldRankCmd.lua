local VoidBattlefieldRankCmd = class("VoidBattlefieldRankCmd", LuaCommandBase)

function VoidBattlefieldRankCmd:create(rankType, pageNo)
    local ret = VoidBattlefieldRankCmd.new()
    
    -- 1 联盟排行 2 服务器排行 3 分组排行
    ret:initWithName("vacant.rank")
    ret:putParam("type", CCInteger:create(tonumber(rankType)))
    -- 分页的页号 从 0 开始
    ret:putParam("page", CCInteger:create(tonumber(pageNo)))
    
    return ret
end

function VoidBattlefieldRankCmd:handleReceive(dict)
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
        CCSafeNotificationCenter:call("postNotification", "VoidBattlefieldRankCmd_DATA_FAIL", params)
        return true
    end

    CCSafeNotificationCenter:call("postNotification", "VoidBattlefieldRankCmd_DATA_SUCCESS", params)
    return true
end

return VoidBattlefieldRankCmd