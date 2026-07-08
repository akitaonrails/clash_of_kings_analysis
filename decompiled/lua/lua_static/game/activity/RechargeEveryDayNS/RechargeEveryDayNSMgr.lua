-- @Author:fenghaibin 
-- @Date: 2020-06-04
-- @Description: 新服连续特惠管理类

local superClass = require("game.controller.KpiActMgr")
local RechargeEveryDayNSMgr = class("RechargeEveryDayNSMgr", superClass)

local _instance = nil
function RechargeEveryDayNSMgr.getInstance()
    if _instance == nil then
        _instance = RechargeEveryDayNSMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function RechargeEveryDayNSMgr:ctor()
    superClass.ctor(self,"57547","RechargeEveryDay_face","new_server_pay_total_every_day")
    self.m_refrehViewEvent = utils.getEventClass():new()
end

function RechargeEveryDayNSMgr:purge()
    superClass.purge(self)
	self.m_data = nil
end

function RechargeEveryDayNSMgr:getRefreshViewEvent(  )
	return self.m_refrehViewEvent
end

function RechargeEveryDayNSMgr:requestInfo( )
    utils.requestServer( 'newserverpaytotaleveryday.data', nil, nil, function ( tbl )
        -- utils.dump(tbl,"newserverpaytotaleveryday.data")
        self.m_data = tbl
        self:reqRewards()
        if self.rewardList then 
            self:getRefreshViewEvent():emit()
        end
	end )
end

function RechargeEveryDayNSMgr:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.m_data.taskDataArray) do
        if not self:getRewards( v.taskReward ) then
            table.insertUnique(rewardIdList,v.taskReward)
        end
    end
    if rewardIdList and self:getRewardRequester() then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function RechargeEveryDayNSMgr:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function RechargeEveryDayNSMgr:onGetRewardDetailBack(data,fromType)
    if not table.isNilOrEmpty(data) then
        if table.isNilOrEmpty(self.rewardList) then
            self.rewardList = data
        else
            for _,v in pairs(data) do
                table.insert(self.rewardList, v)
            end
        end
    end
    self:getRefreshViewEvent():emit()
end

function RechargeEveryDayNSMgr:getRewards( rwdId )
    if self.rewardList then 
        return table.find(self.rewardList, function(cur)
            return cur.id == rwdId
        end)
    else 
        return nil
    end
end

function RechargeEveryDayNSMgr:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", "RechargeEveryDay_face") then
            view = Drequire("game.activity.RechargeEveryDayNS.RechargeEveryDayNSView"):create(self.m_data)
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function RechargeEveryDayNSMgr:getCurrentData(  )
    return self.m_data
end

function RechargeEveryDayNSMgr:getTaskData( )
    local tasksData = {
        commandName = "",
        commandExtParamTbl = {},
        taskXMLName = "new_server_pay_total_every_day",
    }
    tasksData.taskArr = self:processTaskData()
    return tasksData
end

function RechargeEveryDayNSMgr:processTaskData()
    local taskTempData = {}
    if self.m_data and self.m_data.taskDataArray then
        for k,v in ipairs(self.m_data.taskDataArray) do
            local tempone = {}
            tempone.taskId = v.taskId
            tempone.process = v.process
            tempone.targetNum = v.targetNum
            tempone.rewardId = v.taskReward
            tempone.state = "0"
            if tonumber(v.process) >= tonumber(v.targetNum) then
                tempone.state = "1"
            end
            table.insert( taskTempData, tempone )
       end
    end
    return taskTempData
end

return RechargeEveryDayNSMgr