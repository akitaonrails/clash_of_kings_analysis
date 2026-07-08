--[[
    FreyrShipController
    神器活动Controller
]]

local _instance = nil
local FreyrShipController = class("FreyrShipController")

function FreyrShipController.getInstance()
    if not _instance then
        _instance = FreyrShipController.new()
    end

    return _instance
end

function FreyrShipController:purge()
	if _instance then
		_instance = nil 
	end
end

function FreyrShipController:ctor()
    self.crownManager = require("game.crown.CrownManager")

    self.m_taskConfigList = {}
    local requestReward = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("imperial_crown_activity")
    for key, value in pairs(xmlData) do
        value.index = tonumber(value.index)
        self.m_taskConfigList[key] = value
        table.insert(requestReward, value.rewardId)
    end

    -- 需要尽早知道rewardID包含的奖励内容
    GlobalData:call("shared"):call("requestMultiRewardData", requestReward)
    require("game.common.task.TaskCommonController").getInstance():getTaskChangeEvent():add(self.refreshTipsCount, self)
end

function FreyrShipController:refreshTipsCount(tbl)
    if not table.isNilOrEmpty(tbl) and tbl.key ~= "imperialCrown" then
        return
    end

    if tbl and tbl.rewardNum then
        self.m_tipsCount = atoi(tbl.rewardNum)
    end

    self:pushUpdateTipCountMsg()
end

function FreyrShipController:sendGetViewCmd()
    Drequire("game.WelfareIntegrate.FreyrShip.FreyrShipGetViewCmd").create():send()
end

function FreyrShipController:getTaskReward(taskId)
    Drequire("game.WelfareIntegrate.FreyrShip.FreyrShipGetRewardCmd").create(taskId):send()
end

-- 函数必须存在，依赖返回的值来判定是否开启
function FreyrShipController:checkOpen()
    if self:isOpen() then
        if not self.m_init then
            self.m_init = true
            self:sendGetViewCmd()
        end
        return true
    end
    return false
end

function FreyrShipController:isOpen()
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey("imperial_crown_activity") and self.crownManager.isCrownDataReady() then -- 跨服不可以看到
        local obj = ActivityController:call("getActObj", "57590")
        if obj then
            local nowtime = tonumber(GlobalData:call("getWorldTime"))
            local sT = tonumber(obj:getProperty("startTime")) or 0
            local mainCityLv = FunBuildController:call("getMainCityLv")
            local limit = atoi(CCCommonUtilsForLua:getPropByIdGroup("activity_panel", "57590", "para1"))
            if nowtime >= sT and mainCityLv >= limit then
                if isFunOpenByKey("FreyrShip_new") then
                    return not self.m_isAllGet      -- 全部领取后不再显示
                else
                    local crownArr = self.crownManager.getCrownArray()
                    for _, crownData in ipairs(crownArr) do
                        -- 30033503 弗雷的神船
                        if crownData.crown_id == "30033503" and crownData.state == self.crownManager.crownState_notHave then
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

-- 函数不存在，或者返回nil,或者0，则不显示提示数量
function FreyrShipController:getTipsCount()
    local count = 0
    if self.m_tipsCount then
        count = self.m_tipsCount
    elseif self.m_missions then
        local tips_count = 0
        for _, value in pairs(self.m_missions or {}) do
            -- status 0-初始状态，1-达到条件能领奖，2-已领取奖励
            if value.status == "1" then
                tips_count = tips_count + 1
            end
        end
        count = tips_count
    end

    if count == 0 then
        local hasShow = cc.UserDefault:getInstance():getBoolForKey(string.format("FreyrShipActivityShow_%s", PlayerInfoController:getUid()), false)
        if not hasShow then
            count = 1
        end
    end

    return count
end

-- 必须实现的函数，创建对应页面
function FreyrShipController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.FreyrShip.FreyrShipView"):create(viewSize)
    return view
end

-- 必须实现的函数
function FreyrShipController:getObjName()
    return getLang("683001") -- 683001=神船传说
end

-- 必须实现的函数
function FreyrShipController:getObjIcon()
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    local pic = "fulei_entrance.png"
    local spr, isDef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return spr
end

function FreyrShipController:iconTouchCallback(key, iconCell, selectState)
    if key == "FreyrShip" and selectState then
        local tempStr = string.format("FreyrShipActivityShow_%s", PlayerInfoController:getUid())
        local clicked = cc.UserDefault:getInstance():getBoolForKey(tempStr, false)
        if not clicked then
            cc.UserDefault:getInstance():setBoolForKey(tempStr, true)
            self:pushUpdateTipCountMsg()
        end
    end
end

function FreyrShipController:updateViewData(params)
    --[[
        (long) start 活动开始时间
        (long) end 活动结束时间
        (ISFSArray) list 任务列表
            ISFSObject
                (String) id 任务的配置id
                (long) num 已完成的数量
                (long) targetNum 完成任务所需目标值
                (Sting) rewardId 奖励id
                (long) status 任务状态，0-未达到领奖条件，1-达到条件能领奖，2-已领取奖励
    ]]
    local taskList = params.list or {}
    self.m_missions = {}

    local gotCount = 0
    local allCount = 0
    for _, value in ipairs(taskList) do
        if value then
            value.config = self.m_taskConfigList[value.id]
            self.m_missions[value.id] = value

            allCount = allCount + 1
            if atoi(value.status) == 2 then
                gotCount = gotCount + 1
            end
        end
    end
    self.m_isAllGet = gotCount >= allCount
    self:pushUpdateTipCountMsg()
    CCSafeNotificationCenter:postNotification("FreyrShipView:updateView")
end

-- 刷新红点提示数量
function FreyrShipController:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("FreyrShip"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
end

function FreyrShipController:getMissions()
    return self.m_missions or {}
end

function FreyrShipController:getTaskConfig()
    return self.m_taskConfigList or {}
end

function FreyrShipController:onGodTreasureSendAward(dict)
    CCSafeNotificationCenter:postNotification("FreyrShipView:updateView")
end

return FreyrShipController

