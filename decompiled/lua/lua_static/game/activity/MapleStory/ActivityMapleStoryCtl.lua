--格子尺寸
ActivityMapleStoryBoardUnitSize =
{
    WIDTH  = 117,  --宽
    HEIGTH = 117, --高
}

--动画类型
ActivityMapleStoryEventType =
{
    EVENT_NORMAL  = 1,  --普通
    EVENT_SPERIAL = 2,  --特殊
}

--宝藏类型
ActivityMapleStoryTreasureType =
{
    TREASURE_NORMAL  = 1,  --图腾
    TREASURE_BOOK    = 2,  --图鉴
}

ActivityMapleStoryBookStatus =
{
    BOOK_STATUS_NOT_OWN       = -1, --未获得
    BOOK_STATUS_NOT_ACTIVATE  = 0, --拥有未激活
    BOOK_STATUS_ACTIVATED     = 1 --已激活
}

ActivityMapleStoryExploreState =
{
    EXPLORE_STATE_NOT    = 0, --未探索
    EXPLORE_STATE_START  = 1, --探索中
    EXPLORE_STATE_END    = 2  --探索完成
}

local ActivityMapleStoryCtl = class("ActivityMapleStoryCtl")

local _ActivityMapleStoryCtlInstance = nil

function ActivityMapleStoryCtl.getInstance()
    if not _ActivityMapleStoryCtlInstance then
        _ActivityMapleStoryCtlInstance = ActivityMapleStoryCtl.new()
    end
    return _ActivityMapleStoryCtlInstance
end


function ActivityMapleStoryCtl:ctor()
    self.m_data = {}
    self.isInAuto = false
    self.exploreState = false
end

function ActivityMapleStoryCtl:isOpen()
    local isOpen = false
    if CCCommonUtilsForLua:isFunOpenByKey("maple_story") then
        isOpen = true
    end
    return isOpen
end

function ActivityMapleStoryCtl:getOpenLevel()
    local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
    local openLevel = ActivityMapleStoryConfig:getCfgOpenLevel()
    return openLevel
end

----------------------------------------请求主界面数据-------------------------------------------
local ActivityMapleStoryGetDataCommand = class("ActivityMapleStoryGetDataCommand", LuaCommandBase)
function ActivityMapleStoryGetDataCommand:create()
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityMapleStoryGetDataCommand.new()
    ret:initWithName("maplestory.dataView")
    
    return ret
end

function ActivityMapleStoryGetDataCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    
	if params == nil then
		return
	end
    local data = dictToLuaTable(params) or {}
    if data.array and #data.array > 1 then
        -- 后端来不及加sort排序字段，前端先写死，倒序排列
        local reversed = {}
        for i = #data.array, 1, -1 do
            table.insert(reversed, data.array[i])
        end
        data.array = reversed
    end
	ActivityMapleStoryCtl:getInstance().m_data = data
    --dump(ActivityMapleStoryCtl:getInstance().m_data, "ActivityMapleStoryGetDataCommand", 10)
    CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryGetData")
    return true
end

function ActivityMapleStoryCtl:sendCmdGetData()
    local reqCmd = ActivityMapleStoryGetDataCommand:create()
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

----------------------------------------请求地图编辑界面数据-------------------------------------------
local ActivityMapleStoryEditDataCommand = class("ActivityMapleStoryEditDataCommand", LuaCommandBase)
function ActivityMapleStoryEditDataCommand:create(mapId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityMapleStoryEditDataCommand.new()
    ret:initWithName("maplestory.mapView")
    ret:putParam("mapId", CCString:create(mapId))
    return ret
end

function ActivityMapleStoryEditDataCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    if next(tbl) then
        local  ctl = require("game.activity.MapleStory.ActivityMapleStoryCtl").getInstance()
		ctl.editInfo = tbl
	end
    --dump(tbl, "ActivityMapleStoryEditDataCommand", 10)
    CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryGetEditData", params)
    return true
end

function ActivityMapleStoryCtl:sendCmdGetEditViewData(mapId)
    local reqCmd = ActivityMapleStoryEditDataCommand:create(mapId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

----------------------------------------请求点亮图鉴-------------------------------------------
local ActivityMapleStoryActivateBookCommand = class("ActivityMapleStoryActivateBookCommand", LuaCommandBase)
function ActivityMapleStoryActivateBookCommand:create(mapId, tId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityMapleStoryActivateBookCommand.new()
    ret:initWithName("maplestory.illustratedOpen")
    ret:putParam("mapId", CCString:create(mapId))
    ret:putParam("tId", CCString:create(tId))
    return ret
end

function ActivityMapleStoryActivateBookCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    --dump(tbl, "ActivityMapleStoryActivateBookCommand", 10)
    CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryActivateBook", params)
    return true
end

function ActivityMapleStoryCtl:sendCmdActivateBook(mapId, tId)
    local reqCmd = ActivityMapleStoryActivateBookCommand:create(mapId, tId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

----------------------------------------请求图鉴界面数据-------------------------------------------
local ActivityMapleStoryBookDataCommand = class("ActivityMapleStoryBookDataCommand", LuaCommandBase)
function ActivityMapleStoryBookDataCommand:create(mapId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityMapleStoryBookDataCommand.new()
    ret:initWithName("maplestory.illustratedView")
    ret:putParam("mapId", CCString:create(mapId))
    return ret
end

function ActivityMapleStoryBookDataCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    --dump(tbl, "ActivityMapleStoryBookDataCommand", 10)
    CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryGetBookData", params)
    return true
end

function ActivityMapleStoryCtl:sendCmdGetBookViewData(mapId)
    local reqCmd = ActivityMapleStoryBookDataCommand:create(mapId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

----------------------------------------图鉴奖励-------------------------------------------
local ActivityMapleStoryBookRewardCommand = class("ActivityMapleStoryBookRewardCommand", LuaCommandBase)
function ActivityMapleStoryBookRewardCommand:create(mapId, index,rewardId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityMapleStoryBookRewardCommand.new()
    ret:initWithName("maplestory.illustratedReward")
    ret:putParam("mapId", CCString:create(mapId))
    ret:putParam("index", CCInteger:create(index))
    ret:putParam("rewardId", CCString:create(rewardId))
    return ret
end

function ActivityMapleStoryBookRewardCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    --dump(tbl, "ActivityMapleStoryBookRewardCommand", 10)

    if not table.isNilOrEmpty(tbl.rewardData) then
	    createTableFlyReward(tbl.rewardData)
    end
    
    CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryGetBookReward", params)
    return true
end

function ActivityMapleStoryCtl:sendCmdGetBookRewardData(mapId,index,rewardId)
    local reqCmd = ActivityMapleStoryBookRewardCommand:create(mapId,index,rewardId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

----------------------------------------宝藏升级-------------------------------------------
local ActivityMapleStoryTreasureUpCommand = class("ActivityMapleStoryTreasureUpCommand", LuaCommandBase)
function ActivityMapleStoryTreasureUpCommand:create(mapId, tId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityMapleStoryTreasureUpCommand.new()
    ret:initWithName("maplestory.treasureUp")
    ret:putParam("mapId", CCString:create(mapId))
    ret:putParam("tId", CCString:create(tId))
    return ret
end

function ActivityMapleStoryTreasureUpCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    --dump(tbl, "ActivityMapleStoryTreasureUpCommand", 10)
	if next(tbl) then
        local  ctl = require("game.activity.MapleStory.ActivityMapleStoryCtl").getInstance()
		ctl.editInfo = tbl
	end
    CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryTreasureUp")
    return true
end

function ActivityMapleStoryCtl:sendCmdTreasureUp(mapId,tId)
    local reqCmd = ActivityMapleStoryTreasureUpCommand:create(mapId,tId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

----------------------------------------行动-------------------------------------------
local ActivityMapleStoryRunCommandNew = class("ActivityMapleStoryRunCommand", LuaCommandBase)
function ActivityMapleStoryRunCommandNew:create(mapId,times)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityMapleStoryRunCommandNew.new()
    ret:initWithName("maplestory.runEvent")
    ret:putParam("mapId", CCString:create(mapId))
    ret:putParam("times",CCInteger:create(times))
    return ret
end

function ActivityMapleStoryRunCommandNew:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then --b报错了
        CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryRunFaild")
        return tbl
    end
    --dump(tbl, "ActivityMapleStoryRunCommand", 10)
    
    CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryRun", params)
    return true
end

local ActivityMapleStoryRunCommand = class("ActivityMapleStoryRunCommand", LuaCommandBase)
function ActivityMapleStoryRunCommand:create(mapId)
    GameController:call("getInstance"):call("showWaitInterface")
    local ret = ActivityMapleStoryRunCommand.new()
    ret:initWithName("maplestory.runEvent")
    ret:putParam("mapId", CCString:create(mapId))
 
    return ret
end

function ActivityMapleStoryRunCommand:handleReceive(dict)
    GameController:call("getInstance"):call("removeWaitInterface")
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then --b报错了
        CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryRunFaild")
        return tbl
    end
    --dump(tbl, "ActivityMapleStoryRunCommand", 10)
    
    CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryRun", params)
    return true
end

function ActivityMapleStoryCtl:sendCmdRun(mapId)
    local reqCmd = ActivityMapleStoryRunCommand:create(mapId)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

function ActivityMapleStoryCtl:sendCmdRunNew(mapId,times)
    local reqCmd = ActivityMapleStoryRunCommandNew:create(mapId,times)
    if reqCmd ~= nil then
        reqCmd:send()
    end
end

-- 单个护身符等级战力
function ActivityMapleStoryCtl:getSingleMapleGroupPower(groupLv, curLv)
	local summary = PowerCtrl:getInstance():getSummary("Single_maple_group")
	local power = summary:summaryPower(groupLv, curLv)
	return power
end

-- 单个宝藏战力
function ActivityMapleStoryCtl:getSingleMapleTreaturePower(base_id, level)
	local summary = PowerCtrl:getInstance():getSummary("Single_maple_treasure")
	local power = summary:summaryPower(base_id, level)
	return power
end

--单个冒险岛战力
function ActivityMapleStoryCtl:getSingleMapleStoryPower(groupLv, curLv, treasureArray)
    local summary_data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "Single_Maple", "formulaIds")
    if summary_data == "" then
        return 0
    end

    local summary_data_ids = string.split(summary_data, ";") 
    local power1 = 0
    local power2 = 0
    for index, value in ipairs(summary_data_ids) do
        if value == "Single_maple_group" then
            power1 = ActivityMapleStoryCtl:getSingleMapleGroupPower(groupLv, curLv)
        elseif value == "Single_maple_treasure" then
            for i = 1, #treasureArray do
                local cfgId = treasureArray[i].configId
                local cfgBaseId = treasureArray[i].baseConfigId
                local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
                local data = ActivityMapleStoryConfig:getTreasureConfig(cfgId)
                power2 = power2 + ActivityMapleStoryCtl:getSingleMapleTreaturePower(cfgBaseId, data.level)
            end
        end
    end
    local power = power1 + power2;
    return power;
end

return ActivityMapleStoryCtl
