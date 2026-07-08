-- @Author:fenghaibin 
-- @Date: 2019-12-23
-- @Description: 连续特惠控制类

local superClass = require("game.controller.KpiActMgr")
local RechargeEveryDayController = class("RechargeEveryDayController", superClass)

local _instance = nil
function RechargeEveryDayController.getInstance()
    if _instance == nil then
        _instance = RechargeEveryDayController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function RechargeEveryDayController:ctor()
    superClass.ctor(self,"57485","RechargeEveryDay_face","pay_total_every_day")
    self.m_infoEvent = utils.getEventClass():new()
    self.m_refrehViewEvent = utils.getEventClass():new()

	self.m_infoEvent:add(self.onInfoResp,self)
end

function RechargeEveryDayController:purge()
    superClass.purge(self)
	self.m_data = nil
end

function RechargeEveryDayController:getInfoEvent(  )
	return self.m_infoEvent
end

function RechargeEveryDayController:getRefreshViewEvent(  )
	return self.m_refrehViewEvent
end

---------------------------------Command start------------------------------------
local GetInfoCmd = class("GetInfoCmd", LuaCommandBase)
function GetInfoCmd.create()
    local ret = GetInfoCmd.new()
    ret:initWithName("paytotaleveryday.data")
    return ret
end

function GetInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("RechargeEveryDayController GetInfoCmd:handle error+++")
        return tbl
    end

    -- utils.dump(tbl,"RechargeEveryDay GetInfoCmd.handleReceive()")
    RechargeEveryDayController.getInstance().m_data = tbl
    RechargeEveryDayController.getInstance().m_infoEvent:emit(tbl)
    return true
end
---------------------------------Command end------------------------------------

function RechargeEveryDayController:requestInfo( )
	GetInfoCmd.create(self.m_actId):send()
end

function RechargeEveryDayController:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.m_data.taskDataArray) do
        table.insert(rewardIdList,v.taskReward)
    end
    -- utils.dump(rewardIdList, "RechargeEveryDayController:reqRewards")
    if rewardIdList and self:getRewardRequester() then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function RechargeEveryDayController:getRewardRequester()
    local rewardRequster = self.m_rewardRequester
    if not rewardRequster then
        rewardRequster = utils.getReqMultiRewardImplClass():new()
        self.m_rewardRequester = rewardRequster

        rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
            self:onGetRewardDetailBack(data,fromType)
        end
    end
    return rewardRequster
end

function RechargeEveryDayController:onGetRewardDetailBack(data,fromType)
    self.rewardList = data
    self:getRefreshViewEvent():emit()
end

function RechargeEveryDayController:tempEntry(  )
	self:requestInfo()
end

function RechargeEveryDayController:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() and ActivityController.getInstance():isActivityOpenWithTime(self.m_actId) then
        if CCLoadSprite:call("loadDynamicResourceByName", "RechargeEveryDay_face") then
            view = Drequire("game.activity.RechargeEveryDay.RechargeEveryDayView"):create(self.m_data)
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function RechargeEveryDayController:onInfoResp( tbl )
    if not self.rewardList then 
        self:reqRewards()
    else
        self:getRefreshViewEvent():emit()
    end
end

function RechargeEveryDayController:getCurrentData(  )
    return self.m_data
end

function RechargeEveryDayController:getProgressData()
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local processReward = string.splitNSep( self.m_data.processRewardStr, "|;" )
    if processReward then 
        local myPayDayNum = tonumber(self.m_data.myPayDayNum) or 0
        local maxPayDayNum = tonumber(self.m_data.maxPayDayNum) or 0
        local _processNum = math.min( myPayDayNum, maxPayDayNum )
        self.processData = {} 
        for k,v in ipairs(processReward) do 
            local _state = '0'  -- 0：未达成    1：已领取   2：已达成，未领取
            local _reward = v[2]
            local _curScore = tonumber(v[1]) or 0
            if _processNum >= _curScore then
                _state = '1'
            end
            self.processData[#self.processData+1] = {
                reward = _reward, 
                state = _state, 
                rewardIndex = _curScore, 
                target = _curScore, 
                curPro = _processNum, 
                maxPro = maxPayDayNum,
                desTxt = "176959",
            } 
        end
    end
    if self.processData and #(self.processData) > 0 then
        table.sort(self.processData, function (a,b)
            return tonumber(a.target) < tonumber(b.target) 
        end)
        local len = #(self.processData)
        for i = 1, len do
            self.processData[i].getRewardFunc = function()
            end
            if i == 1 then
                self.processData[1].bottom = "0"
            else
                self.processData[i].bottom = self.processData[i - 1].target
            end
        end
    end

    return self.processData
end

function RechargeEveryDayController:getTaskData( )
    local tasksData = {
        commandName = "",
        commandExtParamTbl = {},
        taskXMLName = "pay_total_every_day",
    }

    tasksData.taskArr = self:processTaskData()
    -- if tasksData.taskArr then
    --     utils.dump(tasksData.taskArr,"RechargeEveryDayController:getTaskData tasksData.taskArr")
    -- end
    return tasksData
end

function RechargeEveryDayController:processTaskData()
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

return RechargeEveryDayController