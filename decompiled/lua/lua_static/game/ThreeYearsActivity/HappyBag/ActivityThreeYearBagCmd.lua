
local MSG_REFRESH_HAPPYBAG_LIST = "MSG_REFRESH_HAPPYBAG_LIST"
local MSG_REFRESH_RATE = "MSG_REFRESH_RATE"
ActivityThreeYearBagCmd = class("ActivityThreeYearBagCmd", LuaCommandBase)
function ActivityThreeYearBagCmd:create()
    local ret = ActivityThreeYearBagCmd.new()
    ret:initWithName("luckyBag.info")
    return ret
end

function ActivityThreeYearBagCmd:handleReceive(dict)
   
    if dict:valueForKey("cmd"):getCString() ~= "luckyBag.info" then
        return false
    end
    local tbl = dictToLuaTable(dict)
    local params = dict:objectForKey("params")
    if params:objectForKey("errorCode") ~= nil then
        local pStr = params:valueForKey("errorCode"):getCString()
        MyPrint("ActivityThreeYearBagCmd:handleReceive errorCode",pStr)
            CCCommonUtilsForLua:call("flyText",_lang(pStr))
    end 
    dump(tbl,"ActivityThreeYearBagCmd:handleReceive")   
    ActivityTYController:getInstance():praseHappyBag(tbl)
    CCSafeNotificationCenter:postNotification(MSG_REFRESH_HAPPYBAG_LIST)
    return true
end

-----------------------------------------------------------------------------------------
ActivityOpenLuckyBagCmd = class("ActivityOpenLuckyBagCmd", LuaCommandBase)
function ActivityOpenLuckyBagCmd:create(order_id)
    local ret = ActivityOpenLuckyBagCmd.new()
    ret:initWithName("luckyBag.openLuckyBag")
    return ret
end

function ActivityOpenLuckyBagCmd:handleReceive(dict)
    if dict:valueForKey("cmd"):getCString() ~= "luckyBag.openLuckyBag" then
        return false
    end
    local tbl = dictToLuaTable(dict)
    local params = dict:objectForKey("params")
    if params:objectForKey("errorCode") ~= nil then
        local pStr = params:valueForKey("errorCode"):getCString()
        MyPrint("ActivityOpenLuckyBagCmd:handleReceive errorCode",pStr)
            CCCommonUtilsForLua:call("flyText",_lang(pStr))
        return
    end 
    dump(tbl,"ActivityOpenLuckyBagCmd:handleReceive")   
    ActivityTYController:getInstance():addReward()    
    ActivityTYController:getInstance():praseHappyBag(tbl)
    CCSafeNotificationCenter:postNotification(MSG_REFRESH_HAPPYBAG_LIST)
    return true
end

------------------------------------------------------------------------
ActivityRefreshCmd = class("ActivityRefreshCmd", LuaCommandBase)
function ActivityRefreshCmd:create(order_id)
    local ret = ActivityRefreshCmd.new()
    ret:initWithName("luckyBag.flushLuckyBag")
    return ret
end

function ActivityRefreshCmd:handleReceive(dict)
    if dict:valueForKey("cmd"):getCString() ~= "luckyBag.flushLuckyBag" then
        return false
    end
    local tbl = dictToLuaTable(dict)
    local params = dict:objectForKey("params")
    if params:objectForKey("errorCode") ~= nil then
        local pStr = params:valueForKey("errorCode"):getCString()
        MyPrint("ActivityRefreshCmd:handleReceive errorCode",pStr)
            CCCommonUtilsForLua:call("flyText",_lang(pStr))
    end 
    dump(tbl,"ActivityRefreshCmd:handleReceive")   
    ActivityTYController:getInstance():praseHappyBag(tbl)
    CCSafeNotificationCenter:postNotification(MSG_REFRESH_HAPPYBAG_LIST)
    return true
end

-----------------------------------------------------------------------------
ActivityRadomCmd = class("ActivityRadomCmd", LuaCommandBase)
function ActivityRadomCmd:create(order_id)
    local ret = ActivityRadomCmd.new()
    ret:initWithName("luckyBag.doubleRandom")
    return ret
end

function ActivityRadomCmd:handleReceive(dict)
    if dict:valueForKey("cmd"):getCString() ~= "luckyBag.doubleRandom" then
        return false
    end
    local tbl = dictToLuaTable(dict)
    local params = dict:objectForKey("params")
    if params:objectForKey("errorCode") ~= nil then
        local pStr = params:valueForKey("errorCode"):getCString()
        MyPrint("ActivityRadomCmd:handleReceive errorCode",pStr)
            CCCommonUtilsForLua:call("flyText",_lang(pStr))
    end 
    dump(tbl,"ActivityRadomCmd:handleReceive")   
    ActivityTYController:getInstance():setRateScale(tbl.params.rate)
    CCSafeNotificationCenter:postNotification(MSG_REFRESH_RATE)
    return true
end

return ActivityThreeYearBagCmd
--------------------------------------------------------------------------


