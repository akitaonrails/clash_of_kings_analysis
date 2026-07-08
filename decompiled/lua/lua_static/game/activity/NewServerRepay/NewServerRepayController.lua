-- @Author:fenghaibin 
-- @Date: 2019-12-26
-- @Description: 新服累冲控制类

local superClass = require("game.controller.KpiActMgr")
local NewServerRepayController = class("NewServerRepayController", superClass)

local _instance = nil
function NewServerRepayController.getInstance()
    if _instance == nil then
        _instance = NewServerRepayController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewServerRepayController:ctor()
    superClass.ctor(self,"57487",nil,"new_server_pay_total")
    self.m_infoEvent = utils.getEventClass():new()

    self.m_infoEvent:add(self.onInfoResp,self)
end

function NewServerRepayController:purge()
    superClass.purge(self)
    self.m_data = nil
end

function NewServerRepayController:getInfoEvent(  )
    return self.m_infoEvent
end

---------------------------------Command start------------------------------------
local GetInfoCmd = class("GetInfoCmd", LuaCommandBase)
function GetInfoCmd.create()
    local ret = GetInfoCmd.new()
    ret:initWithName("newserverpaytotal.data")
    return ret
end

function GetInfoCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("NewServerRepayController GetInfoCmd:handle error+++")
        return tbl
    end

    -- utils.dump(tbl,"NewServerRepayController GetInfoCmd.handleReceive()")
    NewServerRepayController.getInstance().m_data = tbl
    NewServerRepayController.getInstance().m_infoEvent:emit(tbl)
    return true
end
---------------------------------Command end------------------------------------

function NewServerRepayController:requestInfo( )
    GetInfoCmd.create(self.m_actId):send()
end

function NewServerRepayController:reqRewards()
    local rewardIdList = {}
    for k,v in ipairs(self.m_data.payRewards) do
        table.insert(rewardIdList,v.rewardId)
    end
    -- utils.dump(rewardIdList, "NewServerRepayController:reqRewards")
    if rewardIdList and self:getRewardRequester() then
        self:getRewardRequester():startReqIds(rewardIdList)
    end
end

function NewServerRepayController:getRewardRequester()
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

function NewServerRepayController:onGetRewardDetailBack(data,fromType)
    -- utils.dump(data, "NewServerRepayController:onGetRewardDetailBack")
    self.rewardList = data
    self:initRepayInfo(self.m_data)
    --self:showView()
    CCSafeNotificationCenter:postNotification("NewServerRepayView_show")
end

function NewServerRepayController:tempEntry(  )
    self:requestInfo()
end

function NewServerRepayController:showView(viewSize)
    local view = nil
    if self:isOpen() and not isCrossServerNow() then
        view = Drequire("game.activity.NewServerRepay.NewServerRepayView"):create(viewSize)
    end
    return view
end

function NewServerRepayController:onInfoResp( tbl )
    if not self.rewardList then 
        self:reqRewards()
    else
        self:initRepayInfo(self.m_data)
        CCSafeNotificationCenter:postNotification("NewServerRepayView_show")
        --self:showView()
        
    end
end

-- 复用累计充值大回馈控制类处理数据方法
function NewServerRepayController:initRepayInfo(tbl)
    -- utils.dump(tbl, "initRepayInfo data is: ", 10)
    -- self.m_startTime = 0
    -- self.m_endTime = 0
    self.repayRewards = {}
    if table.isNilOrEmpty( tbl ) then
        return
    end

    -- self.m_startTime = tonumber(tbl.startTime) / 1000
    -- self.m_endTime = tonumber(tbl.endTime) / 1000
    self.m_newPayPoint = tonumber(tbl.payPoint)
    self.m_oldPayPoint = self.m_newPayPoint

    for key, payRewards in pairs(tbl.payRewards) do
        local tmp = {}
        tmp.point = tonumber(payRewards.point)
        tmp.rewards = {}
        -- for _, reward in pairs(self.rewardList[payRewards.rewardId].data) do
        local rewardsData = table.find( self.rewardList, function ( cur )
            return cur.id == payRewards.rewardId
        end )
        for _, reward in ipairs(rewardsData.data) do
            local struct1 = {}
            local type = tonumber(reward.type)
            struct1.type = type
            if type == RewardTypeConfig.R_EXP then
                struct1.count = tonumber(reward.value)
                struct1.itemid = reward.type
                struct1.orderid = 5
            elseif type == RewardTypeConfig.R_POWER then
                struct1.count = tonumber(reward.value)
                struct1.itemid = struct1.type
                struct1.orderid = 4
            elseif type == RewardTypeConfig.R_GOODS then
                struct1.itemid = reward.value.id
                struct1.count = tonumber(reward.value.num)
                struct1.orderid = 1
            elseif type == RewardTypeConfig.R_EQUIP then
                struct1.itemid = reward.value.id
                struct1.count = tonumber(reward.value.num)
                struct1.orderid = 2
            elseif type == RewardTypeConfig.R_DRAGON_SKILL_ID then
                struct1.itemid = reward.value.id
                struct1.count = tonumber(reward.value.num)
                struct1.orderid = 6
            elseif type == RewardTypeConfig.R_WOOD 
                or type == RewardTypeConfig.R_STONE
                or type == RewardTypeConfig.R_IRON
                or type == RewardTypeConfig.R_FOOD
                or type == RewardTypeConfig.R_SILVER
                or type == RewardTypeConfig.R_GOLD
                or type == RewardTypeConfig.R_CHIP
                or type == RewardTypeConfig.R_DIAMOND
                or type == RewardTypeConfig.R_YINBI
                or type == RewardTypeConfig.R_SANDSTONE
                or type == RewardTypeConfig.R_CARBITE
                or type == RewardTypeConfig.R_MARBLE
                or type == RewardTypeConfig.R_GRANITE
                or type == RewardTypeConfig.R_LIMESTONE
                then
                struct1.count = tonumber(reward.value)
                struct1.itemid = reward.type
                struct1.orderid = 3
            else
                struct1 = nil
            end

            tmp.rewards[#tmp.rewards + 1] = struct1
        end
        self.repayRewards[#self.repayRewards + 1] = tmp
    end
    self.m_faceInfo = tbl.faceInfo
    -- utils.dump(self.repayRewards, " self.repayRewards is: ", 10)
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function NewServerRepayController:getTipsCount()
    return 0
end

-- 必须实现的函数，按钮显示
function NewServerRepayController:checkOpen()
    local obj = ActivityController:call("getInstance"):call("getActObj", "57487")
    if obj then
        self.m_startTime = obj:getProperty("startTime")
        self.m_endTime = obj:getProperty("endTime")
    end

    local now = GlobalData:call("getWorldTime")
    local bTime = false
    if self.m_startTime and self.m_endTime then
        bTime = now > self.m_startTime and now < self.m_endTime
    end
    return self:isOpen() and not isCrossServerNow() and bTime
end

-- 必须实现的函数，创建对应页面
function NewServerRepayController:createView(viewSize)
    return self:showView(viewSize)
end

-- 必须实现的函数：名字
function NewServerRepayController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_actId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function NewServerRepayController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
    local icon = "NewServerRepay_icon.png"
	local scale = 0.8
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

return NewServerRepayController