-- @Author:fenghaibin 
-- @Date: 2019-11-29
-- @Description: 黄金探宝控制类

local superClass = require("game.controller.KpiActMgr")
local GoldDigTreasureController = class("GoldDigTreasureController", superClass)

local _instance = nil
function GoldDigTreasureController.getInstance()
    if _instance == nil then
        _instance = GoldDigTreasureController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function GoldDigTreasureController:ctor()
    superClass.ctor(self,"57468","GoldDigTreasure_face","dig_treasure")
    self.m_infoEvent = utils.getEventClass():new()
    self.m_refreshViewEvent = utils.getEventClass():new()
    self.m_levelUpEvent = utils.getEventClass():new()
    self.m_redDotCount = 0

	self.m_infoEvent:add(self.onInfoResp,self)
end

function GoldDigTreasureController:purge()
    superClass.purge(self)
end

function GoldDigTreasureController:getInfoEvent(  )
	return self.m_infoEvent
end

---------------------------------Command start------------------------------------

local GetInfoCmd = class("GetInfoCmd", LuaCommandBase)
function GetInfoCmd.create()
    local ret = GetInfoCmd.new()
    ret:initWithName("digtreasure.data")
    return ret
end

function GetInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("GoldDigTreasureController GetInfoCmd:handle error+++")
        return tbl
    end

    -- utils.dump(tbl,"GoldDigTreasure GetInfoCmd.handleReceive()")
    GoldDigTreasureController.getInstance().m_data = tbl
    GoldDigTreasureController.getInstance().m_infoEvent:emit(tbl)
    GoldDigTreasureController.getInstance():resetRedCount(tbl)
    return true
end

local GoldDigTreasureLotteryCmd = class("GoldDigTreasureLotteryCmd", LuaCommandBase)
function GoldDigTreasureLotteryCmd.create(numLottery)
    local ret = GoldDigTreasureLotteryCmd.new()
    ret:initWithName("digtreasure.lottery")
    ret:putParam("num",CCInteger:create(numLottery))
    return ret
end

function GoldDigTreasureLotteryCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("GoldDigTreasureLotteryCmd:handle error+++")
        return tbl
    end

    --utils.dump(tbl,"GoldDigTreasure GoldDigTreasureLotteryCmd.handleReceive()")
    createTableFlyReward(tbl.rewardArray)
    CCSafeNotificationCenter:postNotification("GoldDigTreasureLottery_refresh")
    return true
end

local GoldDigTreasureLevelUpCmd = class("GoldDigTreasureLevelUpCmd", LuaCommandBase)
function GoldDigTreasureLevelUpCmd.create()
    local ret = GoldDigTreasureLevelUpCmd.new()
    ret:initWithName("digtreasure.levelup")
    return ret
end

function GoldDigTreasureLevelUpCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("GoldDigTreasureLevelUpCmd:handle error+++")
        return tbl
    end

    -- utils.dump(tbl,"GoldDigTreasureLevelUpCmd.handleReceive()")
    GoldDigTreasureController.getInstance():ackLevelUpData(tbl)
    CCSafeNotificationCenter:postNotification("GoldDigTreasureLottery_refresh")
    return true
end

local RefreshTaskCmd = class("RefreshTaskCmd", LuaCommandBase)
function RefreshTaskCmd.create()
    local ret = RefreshTaskCmd.new()
    ret:initWithName("digtreasure.refreshtask")
    return ret
end

function RefreshTaskCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("GoldDigTreasureController RefreshTaskCmd:handle error+++")
        return tbl
    end

    -- utils.dump(tbl,"GoldDigTreasure RefreshTaskCmd.handleReceive()")
    local data = GoldDigTreasureController.getInstance().m_data
    if not table.isNilOrEmpty( data ) then
        data.taskDataArray = tbl.taskDataArray
        data.refreshTaskGold = tbl.refreshTaskGold
        GoldDigTreasureController.getInstance():resetRedCount(data)
        GoldDigTreasureController.getInstance():reqRewards()
    end
    return true
end

local GetTaskRewardCmd = class("GetTaskRewardCmd", LuaCommandBase)
function GetTaskRewardCmd.create(taskId)
    -- cclog("taskId = %s",taskId)
    local ret = GetTaskRewardCmd.new()
    ret:initWithName("digtreasure.taskfinish")
    ret:putParam("taskId",CCString:create(taskId))
    return ret
end

function GetTaskRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("GoldDigTreasureController GetTaskRewardCmd:handle error+++")
        return tbl
    end
    -- utils.dump(tbl,"GoldDigTreasureController GetTaskRewardCmd.handleReceive()")
    GoldDigTreasureController.getInstance():requestInfo()
    createTableFlyReward(tbl.rewardArray)
    return true
end
---------------------------------Command end------------------------------------

function GoldDigTreasureController:requestInfo( )
	GetInfoCmd.create():send()
end

function GoldDigTreasureController:reqLottery( num )
    GoldDigTreasureLotteryCmd.create(num):send()
end

function GoldDigTreasureController:reqLevelUp( )
    GoldDigTreasureLevelUpCmd.create():send()
end

function GoldDigTreasureController:reqRefreshTask( )
    RefreshTaskCmd.create():send()
end

function GoldDigTreasureController:reqTaskRewards(taskId)
    GetTaskRewardCmd.create(taskId):send()
end

function GoldDigTreasureController:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.m_data.taskDataArray) do
        if not self:getRewards(v.taskReward) then
            table.insert(rewardIdList,v.taskReward)
        end
    end
    for k,v in ipairs(self.m_data.levelConfigArray) do
        if not self:getRewards(v.lotteryReward) then
            table.insert(rewardIdList,v.lotteryReward)
        end
    end

    if table.isNilOrEmpty( rewardIdList ) then
        CCSafeNotificationCenter:postNotification("GoldDigTreasureTask_refresh")
        return
    end

    -- dump(rewardIdList, "GoldDigTreasureController:reqRewards")
    if rewardIdList and self:getRewardRequester() and self:getRewardRequester().startReqIds then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function GoldDigTreasureController:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function GoldDigTreasureController:onGetRewardDetailBack(data,fromType)
    if table.isNilOrEmpty(data) then return end
    if not table.isNilOrEmpty( self.rewardList ) then
        for k,v in ipairs(data) do
            table.insert( self.rewardList, v )
        end
        CCSafeNotificationCenter:postNotification("GoldDigTreasureTask_refresh")
    else
        self.rewardList = data
        self.m_refreshViewEvent:emit(self.m_data)
    end
end

function GoldDigTreasureController:getRewards( index )
    if self.rewardList then 
        return table.find(self.rewardList,function ( cur )
            return cur.id == index and true or false
        end)
    else 
        return nil
    end
end

function GoldDigTreasureController:tempEntry(  )
	self:requestInfo()
end

function GoldDigTreasureController:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", "GoldDigTreasure_face") then
            view = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureView"):create(self.m_data)
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function GoldDigTreasureController:onInfoResp( tbl )
    if not self.rewardList then 
        self:reqRewards()
    else
        self.m_refreshViewEvent:emit(self.m_data)
        CCSafeNotificationCenter:postNotification("GoldDigTreasureTask_refresh")
    end
end

function GoldDigTreasureController:ackLevelUpData(tbl)
    if table.isNilOrEmpty(tbl) then
        return
    end
    self.m_levelUpData = tbl
    if tbl.levelUpSuccessFlag == "1" then
        self.m_levelUpEvent:emit()
    end
end

function GoldDigTreasureController:getCurrentData(  )
    return self.m_data
end

function GoldDigTreasureController:getLevelUpData(  )
    return self.m_levelUpData
end

function GoldDigTreasureController:resetLevelUpData( )
    self.m_levelUpData = nil
end

function GoldDigTreasureController:isTaskHasProcess( )
    return self.m_data and table.find( self.m_data.taskDataArray, function ( cur )
        return cur.process~="0" and cur.finishCount~="1" and true or false 
    end )
end

function GoldDigTreasureController:getRefreshTaskCostGold( )
    return self.m_data and self.m_data.refreshTaskGold
end

function GoldDigTreasureController:isTaskTimeEnd()
    if not self.m_data then
        return false
    end
    local nowtime = getTimeStamp()
    local taskEndTime = tonumber(self.m_data.taskEndTime) / 1000
    return nowtime > taskEndTime
end

function GoldDigTreasureController:getRedDotCount(  )
    if table.isNilOrEmpty( self.m_data )  then
        self:requestInfo()
    end
    return self.m_redDotCount
end

function GoldDigTreasureController:resetRedCount(tbl)
    if not table.isNilOrEmpty(tbl) and not table.isNilOrEmpty(tbl.taskDataArray) then
        local count = self:getTaskCanGetRwdCount( tbl.taskDataArray )
        local ctlType = self:getActContronlType()
        if count > 0 then
            self.m_redDotCount = count
            require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):addDot(self.m_actId,true)
        else
            require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):removeDot(self.m_actId)
        end
    end
end

function GoldDigTreasureController:setRedCountFromPush( tbl )
    if not table.isNilOrEmpty( tbl ) then
        -- utils.dump( tbl, "GoldDigTreasureController:setRedCountFromPush" )
        local ctlType = self:getActContronlType()
        self.m_redDotCount = tonumber(tbl.finishTaskNum)
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):addDot(self.m_actId,true)
    end
end

function GoldDigTreasureController:getActContronlType()
    local xml_page = ActivityController.getInstance():getActivityPageXml()
    for _,v in pairs(xml_page) do 
        if v.call_activity == self.m_actId and v.Control_Type then
            return tonumber(v.Control_Type)
        end
    end
    return 1
end

function GoldDigTreasureController:getTaskCanGetRwdCount( taskData )
    local _cnt = 0
    if not table.isNilOrEmpty(taskData) then 
        for _,v in ipairs(taskData) do 
            if tonumber(v.process)>=tonumber(v.targetNum) and v.finishCount=="0" then
                _cnt = _cnt + 1
            end
        end
    end
    return _cnt 
end

return GoldDigTreasureController