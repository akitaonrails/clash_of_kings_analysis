local GatherMonsterActCommand = {}
local GatherMonsterActViewCommand = class("GatherMonsterActViewCommand", LuaCommandBase)
local GatherMonsterActSummonCommand = class("GatherMonsterActSummonCommand", LuaCommandBase)
local GatherMonsterActRewardCommand = class("GatherMonsterActRewardCommand", LuaCommandBase)
local GatherMonsterActExchangeCommand = class("GatherMonsterActExchangeCommand", LuaCommandBase)

local GatherMonsterActController = require("game.GatherMonsterAct.GatherMonsterActController").getInstance()


-- 初始化
function GatherMonsterActCommand.create()
    local ret = GatherMonsterActViewCommand.new()
    ret:initWithName("summon_monster.view")

    return ret
end

-- 召唤
function GatherMonsterActCommand.createSummon()
    local ret = GatherMonsterActSummonCommand.new()
    ret:initWithName("summon_monster.summon")
    return ret
end

-- 领奖
function GatherMonsterActCommand.createReward(count)
    local ret = GatherMonsterActRewardCommand.new()
    ret:initWithName("summon_monster.claimProgress")
    ret:putParam("count", CCInteger:create(tonumber(count)))
    return ret
end

-- 兑换
function GatherMonsterActCommand.createExchange(itemId)
    local ret = GatherMonsterActExchangeCommand.new()
    ret:initWithName("summon_monster.redemption")
    ret:putParam("itemId", CCString:create(tostring(itemId)))
    return ret
end

function GatherMonsterActViewCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    GatherMonsterActController:updateServerData(tbl)
    CCSafeNotificationCenter:postNotification("GatherMonsterActView_refreshView")
    GatherMonsterActController:pushUpdateTipCountMsg(true)
    return true
end

function GatherMonsterActSummonCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    GatherMonsterActController:updateMonsterSummon(tbl)
    CCSafeNotificationCenter:postNotification("GatherMonsterActView_refreshView")

    return true
end

function GatherMonsterActRewardCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    createTableFlyReward(tbl.rewardArr)

    GatherMonsterActController:updateProgress(tbl)
    CCSafeNotificationCenter:postNotification("GatherMonsterActView_refreshView")
    return true
end

function GatherMonsterActExchangeCommand:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    GatherMonsterActController:updateExchange(tbl)

    if tbl and tbl.itemId and tbl.num then
        local arr = {}
        local t = {}
        t.type = "7"
        t.value = {}
        t.value.itemId = tbl.itemId
        t.value.rewardAdd = tbl.num
        table.insert(arr, t)
        local rwdArr = luaToArray(arr)    
        PortActController:call("flyReward", rwdArr, false)
    end

    CCSafeNotificationCenter:postNotification("GatherMonsterActView_refreshView")
    CCSafeNotificationCenter:postNotification("GatherMonsterActExchangeView_refresh")

    return true
end

return GatherMonsterActCommand
