-- @Author:fenghaibin 
-- @Date: 2020-02-03
-- @Description: 情人节主题祝福活动控制类

-- local superClass = require("game.controller.KpiActMgr")
local superClass = require("game.activity.ChristmasWishes.ChristmasWishesController")
local ValentinesDayWishesController = class("ValentinesDayWishesController", superClass)

local _instance = nil
function ValentinesDayWishesController.getInstance()
    if _instance == nil then
        _instance = ValentinesDayWishesController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function ValentinesDayWishesController:ctor()
    -- superClass.ctor(self,"57476","ChristmasWishes_face","lottery_task")
    superClass:ctor()
    self.m_infoEvent = utils.getEventClass():new()
    self.m_refreshViewEvent = utils.getEventClass():new()
    self.m_redDotCount = 0

	self.m_infoEvent:add(self.onInfoResp,self)
end

---------------------------------Command start------------------------------------
local GetActivityInfoCmd = class("GetActivityInfoCmd", LuaCommandBase)
function GetActivityInfoCmd.create(activityId)
    local ret = GetActivityInfoCmd.new()
    ret:initWithName("festivalview.data")
    ret:putParam("activityId",CCString:create(activityId))
    return ret
end

function GetActivityInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ValentinesDayWishesController GetActivityInfoCmd:handle error+++")
        return tbl
    end
    -- utils.dump(tbl,"ValentinesDayWishes GetActivityInfoCmd.handleReceive()")
    ValentinesDayWishesController.getInstance().m_data = tbl
    ValentinesDayWishesController.getInstance().m_infoEvent:emit(tbl)
    ValentinesDayWishesController.getInstance():resetRedCount(tbl)
    return true
end

local GetTaskRewardCmd = class("GetTaskRewardCmd", LuaCommandBase)
function GetTaskRewardCmd.create(activityId, taskId)
    -- cclog("taskId = %s",taskId)
    local ret = GetTaskRewardCmd.new()
    ret:initWithName("festivalview.reward1")
    ret:putParam("activityId",CCString:create(activityId))
    ret:putParam("taskId",CCString:create(taskId))
    return ret
end

function GetTaskRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("ValentinesDayWishesController GetTaskRewardCmd:handle error+++")
        return tbl
    end
    -- utils.dump(tbl,"ValentinesDayWishes GetTaskRewardCmd.handleReceive()")
    ValentinesDayWishesController.getInstance():requestInfo()
    createTableFlyReward(tbl.rewardArray)
    return true
end
---------------------------------Command end------------------------------------

function ValentinesDayWishesController:requestInfo( )
	GetActivityInfoCmd.create(self.m_actId):send()
end

function ValentinesDayWishesController:reqTaskRewards(taskId)
    GetTaskRewardCmd.create(self.m_actId, taskId):send()
end

function ValentinesDayWishesController:showView(  )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if CCLoadSprite:call("loadDynamicResourceByName", "ChristmasWishes_face") then
            view = Drequire("game.activity.ValentinesDayWishes.ValentinesDayWishesView"):create()
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function ValentinesDayWishesController:onGetRewardDetailBack(data,fromType)
    -- utils.dump(data, "ValentinesDayWishesController:onGetRewardDetailBack", 10)
    self.rewardList = data
    self.m_refreshViewEvent:emit(self.m_data)
    -- self:resetRedCount(self.m_data)
end

function ValentinesDayWishesController:onInfoResp( tbl )
    if not self.rewardList then 
        self:reqRewards()
    else
        CCSafeNotificationCenter:postNotification("ChristmasWishesTask_refresh")
        self.m_refreshViewEvent:emit(self.m_data)
        -- self:resetRedCount(self.m_data)
    end
end

function ValentinesDayWishesController:getGambleRwdLeftNum()
    local count = 0
    if self.m_data and self.m_data.gambleGoodsArray then
        for _,v in ipairs(self.m_data.gambleGoodsArray) do
            if tonumber(v.lotteryLimit) > 0 then
                count = count + tonumber(v.lastGambleNum)
            end
        end
    end
    return count
end

function ValentinesDayWishesController:getRedDotCount(  )
    if table.isNilOrEmpty( self.m_data )  then
        self:requestInfo()
    end
    return self.m_redDotCount
end

function ValentinesDayWishesController:resetRedCount(tbl)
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

function ValentinesDayWishesController:setRedCountFromPush( tbl )
    if not table.isNilOrEmpty( tbl ) then
        local ctlType = self:getActContronlType()
        self.m_redDotCount = tonumber(tbl.finishTaskNum)
        require("game.RedDotMgr.KpiActRedDotMgr").getInstance(ctlType):addDot(self.m_actId,true)
    end
end

function ValentinesDayWishesController:getActContronlType()
    local xml_page = ActivityController.getInstance():getActivityPageXml()
    -- utils.dump(xml_page,"getActContronlType")
    for _,v in pairs(xml_page) do 
        if v.call_activity == self.m_actId and v.Control_Type then
            return tonumber(v.Control_Type)
        end
    end
    return 1
end

function ValentinesDayWishesController:getTaskCanGetRwdCount( taskData )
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

return ValentinesDayWishesController