FourthAnniversaryCmd = FourthAnniversaryCmd or {}

FourthAnniversaryMakesign = class("FourthAnniversaryMakesign", LuaCommandBase)
FourthAnniversaryShare = class("FourthAnniversaryShare", LuaCommandBase)
FourthAnniversaryRefresh = class("FourthAnniversaryRefresh", LuaCommandBase)
FourthAnniversaryGetRecord = class("FourthAnniversaryGetRecord", LuaCommandBase)
FourthAnniversarySharereport = class("FourthAnniversarySharereport", LuaCommandBase)

-- 签到领奖
function FourthAnniversaryMakesign.create()
    -- Dprint("FourthAnniversaryMakesign:create")
    local ret = FourthAnniversaryMakesign.new()
    ret:initWithName("fourth.anniversary.makesign")
    return ret
end

-- "params" = {
--     "rewardhero" = {
--         1 = {
--             "type"  = "7"
--             "value" = {
--                 "count"      = "85"
--                 "itemId"     = "200350"
--                 "para1"      = "110"
--                 "para2"      = "100"
--                 "rewardAdd"  = "5"
--                 "uuid"       = "b17378a4a3a8494e9f9c9f61583f06cb"
--                 "vanishTime" = "0"
--             }
--         }
--     }
--     "rewarditem" = {
--         1 = {
--             "type"  = "7"
--             "value" = {
--                 "count"      = "90"
--                 "itemId"     = "200350"
--                 "para1"      = "110"
--                 "para2"      = "100"
--                 "rewardAdd"  = "5"
--                 "uuid"       = "b17378a4a3a8494e9f9c9f61583f06cb"
--                 "vanishTime" = "0"
--             }
--         }
--     }
-- }
function FourthAnniversaryMakesign:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("FourthAnniversaryMakesign:handleReceive | parse flag = ", flag)
    if type(flag) == "boolean" then
        return flag
    end

    -- dump(dictToLuaTable(dict), "FourthAnniversaryMakesign:handleReceive", 5)
    local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
    FourthAnniversaryData.m_registerReceived = true
    FourthAnniversaryData.m_registerCurTimes = FourthAnniversaryData.m_registerCurTimes + 1

    local reward = {}
    if flag.rewarditem then -- 签到奖励
        for k, v in pairs(flag.rewarditem) do
            table.insert(reward, v)
        end
    end
    if flag.rewardhero then -- 英雄碎片奖励
        for k, v in pairs(flag.rewardhero) do
            table.insert(reward, v)
        end
    end
    if #reward > 0 then
        PortActController:call("flyReward", luaToArray(reward), true)
        local rwdInfo = RewardController:call("retReward", luaToArray(reward))
        Dprint("FourthAnniversaryMakesign:handleReceive rwdInfo = ", rwdInfo)
        CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
    end

    CCSafeNotificationCenter:postNotification("FOURTH_ANNIVERSARY_REGISTER_DATA_REFRESH")
    CCSafeNotificationCenter:postNotification("FOURTH_ANNIVERSARY_REGISTER_SUCCEED")
    return true
end

-- 分享领奖
function FourthAnniversaryShare.create()
    -- Dprint("FourthAnniversaryShare:create")
    local ret = FourthAnniversaryShare.new()
    ret:initWithName("fourth.anniversary.share")
    return ret
end

function FourthAnniversaryShare:handleReceive(dict)
    local flag, params = self:parseMsg(dict, false)
    Dprint("FourthAnniversaryShare:handleReceive | parse flag = ", flag)
    if type(flag) == "boolean" then
        return flag
    end

    -- dump(dictToLuaTable(dict), "FourthAnniversaryShare:handleReceive", 5)
    local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
    FourthAnniversaryData.m_shareReceived = true

    local rewardshare = params:objectForKey("rewardshare")
    if rewardshare then
        PortActController:call("flyReward", rewardshare, true)
        local rwdInfo = RewardController:call("retReward", rewardshare)
        Dprint("FourthAnniversaryMakesign:handleReceive rwdInfo = ", rwdInfo)
        CCCommonUtilsForLua:call("flyHint", "", "", rwdInfo)
    end

    CCSafeNotificationCenter:postNotification("FOURTH_ANNIVERSARY_RECORD_DATA_REFRESH")
    return true
end

-- 更新数据
function FourthAnniversaryRefresh.create()
    -- Dprint("FourthAnniversaryRefresh:create")
    local ret = FourthAnniversaryRefresh.new()
    ret:initWithName("fourth.anniversary.refresh")
    return ret
end

function FourthAnniversaryRefresh:handleReceive(dict)
    local flag, params = self:parseMsg(dict, false)
    Dprint("FourthAnniversaryRefresh:handleReceive | parse flag = ", flag)
    if type(flag) == "boolean" then
        return flag
    end

    -- dump(dictToLuaTable(dict), "FourthAnniversaryRefresh:handleReceive", 5)
    local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
    FourthAnniversaryData:initData(params)

    CCSafeNotificationCenter:postNotification("FOURTH_ANNIVERSARY_REGISTER_DATA_REFRESH")
    CCSafeNotificationCenter:postNotification("FOURTH_ANNIVERSARY_RECORD_DATA_REFRESH")
    return true
end

-- 获取历程数据
function FourthAnniversaryGetRecord.create()
    -- Dprint("FourthAnniversaryGetRecord:create")
    local ret = FourthAnniversaryGetRecord.new()
    ret:initWithName("fourth.anniversary.getrecord")
    return ret
end

function FourthAnniversaryGetRecord:handleReceive(dict)
    local flag, params = self:parseMsg(dict, false)
    Dprint("FourthAnniversaryGetRecord:handleReceive | parse flag = ", flag)
    if type(flag) == "boolean" then
        return flag
    end

    -- dump(dictToLuaTable(dict), "FourthAnniversaryGetRecord:handleReceive", 5)
    local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
    FourthAnniversaryData:initRecordData(params)

    -- CCSafeNotificationCenter:postNotification("FOURTH_ANNIVERSARY_REGISTER_DATA_REFRESH")
    CCSafeNotificationCenter:postNotification("FOURTH_ANNIVERSARY_RECORD_DATA_REFRESH")
    return true
end

-- 获取分享链接
function FourthAnniversarySharereport.create()
    -- Dprint("FourthAnniversarySharereport:create")
    local ret = FourthAnniversarySharereport.new()
    ret:initWithName("fourth.anniversary.sharereport")
    return ret
end

function FourthAnniversarySharereport:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("FourthAnniversarySharereport:handleReceive | parse flag = ", flag)
    if type(flag) == "boolean" then
        return flag
    end

    -- dump(dictToLuaTable(dict), "FourthAnniversarySharereport:handleReceive", 5)
    if params:objectForKey("url") then
        local FourthAnniversaryData = require("game.activity.FourthAnniversary.FourthAnniversaryData").getInstance()
        FourthAnniversaryData.m_shareDataURL = params:valueForKey("url"):getCString()
    end
    CCSafeNotificationCenter:postNotification("FOURTH_ANNIVERSARY_REPORT_DATA_REFRESH")

    return true
end

return FourthAnniversaryCmd