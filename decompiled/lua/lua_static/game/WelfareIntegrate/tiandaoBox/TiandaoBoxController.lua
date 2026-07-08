--[[
    TiandaoBoxController
    天道宝箱数据管理Controller
]]

local _instance = nil
local TiandaoBoxController = class("TiandaoBoxController")
TiandaoBoxController.__index = TiandaoBoxController


function TiandaoBoxController.getInstance()
    if not _instance then
        -- 资源加载提前一点
        -- DEBUG_TIME_BEGIN("TiandaoBoxController")
        CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
        CCLoadSprite:call("loadDynamicResourceByName", "TiandaoBox_face")
        CCLoadSprite:call("loadDynamicResourceByName", "godGift_face")
        -- DEBUG_TIME_END("TiandaoBoxController")
        _instance = TiandaoBoxController.new()
    end

    return _instance
end

function TiandaoBoxController:purge()
	if _instance then
		_instance = nil 
	end
end


function TiandaoBoxController:ctor()
    self.m_canBuy = false
    return self
end

function TiandaoBoxController:sendGetViewCmd()
    Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxGetViewCmd").create():send()
end

function TiandaoBoxController:getTaskReward(taskId)
    Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxGetRewardCmd").create(taskId):send()
end

-- 函数必须存在，依赖返回的值来判定是否开启
function TiandaoBoxController:checkOpen()
    if self:isOpen() then
        if not self.m_init then
            self.m_init = true
            self:sendGetViewCmd()
        end
        return true
    end
    return false
end

function TiandaoBoxController:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("god_treasure_bow") and not isCrossServerNow() then -- 跨服不可以看到
        local obj = ActivityController:call("getActObj", "57472")
        if obj then
            local nowtime = tonumber(GlobalData:call("getWorldTime"))
            local sT = tonumber(obj:getProperty("startTime")) or 0
            local eT = tonumber(obj:getProperty("endTime")) or 0
            -- Dprint("MergeServerController:isOpen",sT,eT,nowtime)
            if nowtime >= sT  and nowtime < eT then
                return true
            end
        end
    end
    return false
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function TiandaoBoxController:getTipsCount()
    -- dump(self.m_missions, "getTipsCount self.m_missions")
    if self.m_missions then
        local tips_count = 0
        for _, value in pairs(self.m_missions or {}) do
            -- status 0-初始状态，1-达到条件能领奖，2-已领取奖励
            if value.status == "1" then
                tips_count = tips_count + 1
            end
        end
        return tips_count
    end
    return 0
end

-- 必须实现的函数，创建对应页面
function TiandaoBoxController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxView"):create(viewSize)
    return view
end

-- 必须实现的函数
function TiandaoBoxController:getObjName()
    return getLang("10200043") -- 10200043=励精图治
end

-- 必须实现的函数
function TiandaoBoxController:getObjIcon()
    local pic = "tiandao_box_icon.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    if not isDef then
        spr:setScale(0.7)
    end
    return spr
end

function TiandaoBoxController:updateViewData(params)
    --[[
        * @t|godTreasure.getView|活动界面，能买礼包他条件是在canBuyStart、canBuyEnd之间，且isSendingAward是false
            * @r|canBuyStart|long|能买礼包的开始时间，毫秒
            * @r|canBuyEnd|long|能买礼包的结束时间，毫秒
            * @r|isSendingAward|是否在发放奖励过程中
            * ------ 在不能购买的时候，不传以下字段：-------
            * @r|itemNum|int|道具数量
            * @r|payed|boolean|是否已经付费
            * @r|missions|array|任务列表
            *   @r|missionId|String|任务id
            *   @r|needTimes|int|任务需要的次数
            *   @r|status|byre|任务状态，0-初始状态，1-达到条件能领奖，2-已领取奖励
            *   @r|value|int|任务达成条件的次数
    ]]

    self.m_view_data = params or {}
    self.m_canBuyStart  = (tonumber(self.m_view_data["canBuyStart"]) or 0)/1000
    self.m_canBuyEnd    = (tonumber(self.m_view_data["canBuyEnd"]) or 0)/1000

    local now = getTimeStamp()
    self.m_canBuy = now >= self.m_canBuyStart and now < self.m_canBuyEnd and self.m_view_data["isSendingAward"] == "0"
    -- 先清除数据，免得出错
    self.m_itemNum = "0"
    self.m_payed = false
    self.m_missions = {}

    if self.m_canBuy then
        self.m_itemNum = self.m_view_data["itemNum"] or "0"
        self.m_payed = self.m_view_data["payed"] == "1"
        local missions = self.m_view_data["missions"] or {}
        -- dump(missions, "missions")
        for _, value in ipairs(missions) do
            if value then
                self.m_missions[value.missionId] = value
            end
        end
    end

    self:pushUpdateTipCountMsg()
    CCSafeNotificationCenter:postNotification(MessageType.MSG_TIANDAO_BOX_VIEW_TASK)
end

function TiandaoBoxController:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("TiandaoBox"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

function TiandaoBoxController:getMissions()
    return self.m_missions or {}
end

function TiandaoBoxController:getBoxId()
    return self.m_payed and "36002121" or "36002150"  -- 36002121 励精图治宝箱   36002150 勤政宝箱
end

function TiandaoBoxController:onGodTreasureSendAward(dict)
    local tbl = dictToLuaTable(dict)
    self.m_canBuyStart  = (tonumber(self.m_view_data["canBuyStart"]) or 0)/1000
    self.m_canBuyEnd    = (tonumber(self.m_view_data["canBuyEnd"]) or 0)/1000
    local now = getTimeStamp()
    self.m_canBuy = now >= self.m_canBuyStart and now < self.m_canBuyEnd and self.m_view_data["isSendingAward"] == "0"

    CCSafeNotificationCenter:postNotification(MessageType.MSG_TIANDAO_BOX_VIEW_TASK)
end

function TiandaoBoxController:onGodTreasureBuy(dict)
    -- dump(dictToLuaTable(dict), "onGodTreasureBuy")
    -- self:sendGetViewCmd()
    self.m_payed = true
    CCSafeNotificationCenter:postNotification(MessageType.MSG_TIANDAO_BOX_VIEW_TASK)
    CCSafeNotificationCenter:postNotification(MessageType.MSG_TIANDAO_BOX_UPGRADE_VIEW)
end


return TiandaoBoxController

