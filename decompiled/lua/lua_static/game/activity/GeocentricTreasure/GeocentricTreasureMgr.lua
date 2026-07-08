-- @Author:fenghaibin 
-- @Date: 2020-07-31
-- @Description: 地心探宝控制类

local superClass = require("game.controller.KpiActMgr")
local GeocentricTreasureMgr = class("GeocentricTreasureMgr", superClass)

local _instance = nil
function GeocentricTreasureMgr.getInstance()
    if _instance == nil then
        _instance = GeocentricTreasureMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function GeocentricTreasureMgr:ctor()
    superClass.ctor(self,"57565","GoldDigTreasure_face","geo_tresasure")
    self.m_infoEvent = utils.getEventClass():new()
    self.m_levelUpEvent = utils.getEventClass():new()
    self.m_refreshViewEvent = utils.getEventClass():new()
    self.m_redDotCount = 0

    self.m_infoEvent:add(self.onInfoResp,self)
end

function GeocentricTreasureMgr:getRedDotCountEvent()
    local redDotCountEvent = self.m_redDotCountEvent
    if not redDotCountEvent then
        redDotCountEvent = utils.getEventClass():create()
        self.m_redDotCountEvent = redDotCountEvent
    end
    return redDotCountEvent
end

function GeocentricTreasureMgr:reset()
    self.m_openFlag = nil
    self.m_data = nil
    self.rewardList = nil
end

function GeocentricTreasureMgr:getInfoEvent(  )
	return self.m_infoEvent
end

function GeocentricTreasureMgr:requestInfo( )
    utils.requestServer( 'geocentric.data', nil, nil, function ( tbl )
        self.m_data = tbl
        self.m_infoEvent:emit(tbl)
        self:resetRedCount(tbl)
	end )
end

function GeocentricTreasureMgr:reqLottery( num )
    utils.requestServer( 'geocentric.lottery', 
    { {"num",CCInteger:create(num)} }, nil, function ( tbl )
        createTableFlyReward(tbl.rewardArray)
        CCSafeNotificationCenter:postNotification("GeocentricTreasureLottery_refresh")
	end )
end

function GeocentricTreasureMgr:reqLevelUp( )
    utils.requestServer( 'geocentric.levelup', nil, nil, function ( tbl )
        self:ackLevelUpData(tbl)
        CCSafeNotificationCenter:postNotification("GeocentricTreasureLottery_refresh")
	end )
end

function GeocentricTreasureMgr:reqTaskRewards(taskId)
    utils.requestServer( 'geocentric.taskfinish', 
    { {"taskId",CCString:create(taskId)} }, nil, function ( tbl )
        createTableFlyReward(tbl.rewardArray)
        self:setTaskRwdGet(taskId)
        self:resetRedCount(self.m_data)
        CCSafeNotificationCenter:postNotification("GeocentricTreasureLottery_refresh")
        CCSafeNotificationCenter:postNotification("GeocentricTreasureTask_refresh")
	end )
end

function GeocentricTreasureMgr:setTaskRwdGet(taskId)
    if self.m_data and self.m_data.taskDataArray then
        local taskList = self.m_data.taskDataArray
        local findTask = table.find(taskList, function(cur)
            return cur.taskId == taskId
        end)
        if not table.isNilOrEmpty(findTask) then
            findTask.finishCount = "1"
        end
    end
end

function GeocentricTreasureMgr:reqRewards()
    if table.isNilOrEmpty(self.m_data) then
        return
    end

    local rewardIdList = {}
    if self.m_data.taskDataArray then
        for k,v in ipairs(self.m_data.taskDataArray) do
            if not self:getRewards(v.taskReward) then
                table.insert(rewardIdList,v.taskReward)
            end
        end
    end
    if self.m_data.levelConfigArray then
        for k,v in ipairs(self.m_data.levelConfigArray) do
            if not self:getRewards(v.lotteryReward) then
                table.insert(rewardIdList,v.lotteryReward)
            end
        end
    end
    if table.isNilOrEmpty( rewardIdList ) then
        CCSafeNotificationCenter:postNotification("GeocentricTreasureTask_refresh")
        return
    end

    if rewardIdList and self:getRewardRequester() and self:getRewardRequester().startReqIds then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function GeocentricTreasureMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function GeocentricTreasureMgr:onGetRewardDetailBack(data,fromType)
    if table.isNilOrEmpty(data) then return end
    if not table.isNilOrEmpty( self.rewardList ) then
        for k,v in ipairs(data) do
            table.insert( self.rewardList, v )
        end
        CCSafeNotificationCenter:postNotification("GeocentricTreasureTask_refresh")
    else
        self.rewardList = data
        self.m_refreshViewEvent:emit(self.m_data)
    end
end

function GeocentricTreasureMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList,function ( cur )
            return cur.id == rwdId and true or false
        end)
    else 
        return nil
    end
end

function GeocentricTreasureMgr:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if self:isResReady() then
            view = Drequire("game.activity.GeocentricTreasure.GeocentricTreasureView"):create(self.m_data)
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function GeocentricTreasureMgr:onInfoResp( tbl )
    if not self.rewardList then 
        self:reqRewards()
    else
        self.m_refreshViewEvent:emit(self.m_data)
        CCSafeNotificationCenter:postNotification("GeocentricTreasureTask_refresh")
    end
end

function GeocentricTreasureMgr:ackLevelUpData(tbl)
    if table.isNilOrEmpty(tbl) then
        return
    end
    self.m_levelUpData = tbl
    if tbl.levelUpSuccessFlag == "1" then
        self.m_levelUpEvent:emit()
    end
end

function GeocentricTreasureMgr:getCurrentData(  )
    return self.m_data
end

function GeocentricTreasureMgr:getLevelUpData(  )
    return self.m_levelUpData
end

function GeocentricTreasureMgr:resetLevelUpData( )
    self.m_levelUpData = nil
end

function GeocentricTreasureMgr:isTaskHasProcess( )
    return self.m_data and table.find( self.m_data.taskDataArray, function ( cur )
        return cur.process~="0" and cur.finishCount~="1" and true or false 
    end )
end

function GeocentricTreasureMgr:isTaskTimeEnd()
    if not self.m_data then
        return false
    end
    local nowtime = getTimeStamp()
    local taskEndTime = tonumber(self.m_data.taskEndTime) / 1000
    return nowtime > taskEndTime
end

function GeocentricTreasureMgr:getRedDotCount(  )
    if table.isNilOrEmpty( self.m_data )  then
        self:requestInfo()
    end
    return self.m_redDotCount
end

function GeocentricTreasureMgr:resetRedCount(tbl)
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

function GeocentricTreasureMgr:setRedCountFromPush( tbl )
    if not table.isNilOrEmpty( tbl ) then
        local ctlType = self:getActContronlType()
        self.m_redDotCount = tonumber(tbl.finishTaskNum)
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):addDot(self.m_actId,true)
        self:getRedDotCountEvent():emit()
    end
end

function GeocentricTreasureMgr:getActContronlType()
    local xml_page = ActivityController.getInstance():getActivityPageXml()
    for _,v in pairs(xml_page) do 
        if v.call_activity == self.m_actId and v.Control_Type then
            return tonumber(v.Control_Type)
        end
    end
    return 1
end

function GeocentricTreasureMgr:getTaskCanGetRwdCount( taskData )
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

function GeocentricTreasureMgr:getActivityPageId()
    return '9012555'
end

return GeocentricTreasureMgr