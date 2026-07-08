-- 周卡
local GreenServerWeekCardController = class("GreenServerWeekCardController")
local CardType = { WeekCard = 1, MonthCard = 2 }
local RewardState = { Doing = 0, Complete = 1, Received = 2 }

local _instance = nil
function GreenServerWeekCardController.getInstance()
    if _instance == nil then
        _instance = GreenServerWeekCardController.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function GreenServerWeekCardController:ctor()
    self.m_activityId = "57780"
    self.m_data = {}
    self.isRequest = false
end

-- 必须实现的函数，按钮显示
function GreenServerWeekCardController:checkOpen()
    -- 跨服屏蔽
    if isCrossServerNow() then
        return false
    end
    if not CCCommonUtilsForLua:isFunOpenByKey("special_week_card") then
        return false
    end
    local needDay = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para2")
    if not string.isNilOrEmpty(needDay) then
        local curDay = utils.getCurrentOpenServerDay()
        if curDay < tonumber(needDay) + 1 then
            return false
        end
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.m_activityId)
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function GreenServerWeekCardController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function GreenServerWeekCardController:createView(viewSize)
    local view = Drequire("game.GreenServerCard.GreenServerCardView"):create(CardType.WeekCard, viewSize)
    return view
end

-- 必须实现的函数：名字
function GreenServerWeekCardController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "name")
    local name = objName and getLang(objName) or ""
    return name
end

function GreenServerWeekCardController:getActDesc()
    local desc = getLang(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "desc_info"))
    return desc
end

-- 必须实现的函数:图片
function GreenServerWeekCardController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "GreenServerCard_face")
    local icon = "greenCard_icon_zhouka.png"
    local scale = 1
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
        tpic:setScale(scale)
    end
    return tpic
end

function GreenServerWeekCardController:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    if not self.isRequest then
        self.isRequest = true
        self:reqUIData()
        return 0
    end
    local count = 0
    if self.m_data then
        local tiers = self.m_data.rewardTiers
        if tiers then
            local isPay = self.m_data.isPay
            for _, tier in ipairs(tiers) do
                if tonumber(tier.state) == RewardState.Complete then
                    count = count + 1
                end
                if isPay and tonumber(tier.payState) == RewardState.Complete then
                    count = count + 1
                end
            end
        end
    end

    return count
end

function GreenServerWeekCardController:reqUIData()
    utils.requestServer('specialWeekCard.data', nil, nil, function(tbl)
        self:parseData(tbl)
        gNotifierCenter:trigger("GreenServerCardView_refresh", tbl)
        self:pushUpdateTipCountMsg(true)
    end, nil)
end

-- 一键领取所有可达奖励
function GreenServerWeekCardController:reqReward(callback)
    utils.requestServer('specialWeekCard.reward', nil, nil, function(tbl)
        if tbl then
            self:parseData(tbl)
            gNotifierCenter:trigger("GreenServerCardView_refresh", tbl)
            self:pushUpdateTipCountMsg(true)
            -- 客户端进行合并
            local total = {}
            local mult = 1
            if tbl.mult then
                mult = tonumber(tbl.mult)
            end
            local function mergeReward(rewardArray)
                if rewardArray then
                    for _, rwd in ipairs(rewardArray) do
                        if rwd and rwd.value and rwd.value.rewardAdd then
                            local fixValue = tonumber(rwd.value.rewardAdd) * mult
                            rwd.value.rewardAdd = tostring(fixValue)
                        end
                        table.insert(total, rwd)
                    end
                end
            end
            mergeReward(tbl.freeRewardArr)
            mergeReward(tbl.payRewardArr)
            if #total > 0 then
                createTableFlyReward(total)
            end
        end
        if callback then callback(tbl) end
    end, nil)
end

function GreenServerWeekCardController:parseData(tbl)
    self.m_data = tbl or {}

    local rewardList = {}
    local tiers = self.m_data and self.m_data.rewardTiers or {}
    for _, tier in ipairs(tiers) do
        if tier.reward then
            local reward = GlobalData:call("getCachedRewardData", tostring(tier.reward))
            if not reward then
                table.insert(rewardList, tostring(tier.reward))
            end
        end
        if tier.payReward then
            local reward = GlobalData:call("getCachedRewardData", tostring(tier.payReward))
            if not reward then
                table.insert(rewardList, tostring(tier.payReward))
            end
        end
    end
    if #rewardList > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardList)
    end
end

-- 接收积分变化推送 push.special.week.card.score
function GreenServerWeekCardController:onPushScore(data)
    if not data then return end
    if data.activityId and tostring(data.activityId) ~= self.m_activityId then
        return
    end
    if data.score and self.m_data then
        self.m_data.score = tonumber(data.score) or self.m_data.score
        local score = self.m_data.score
        for _, tier in ipairs(self.m_data.rewardTiers or {}) do
            local point = tonumber(tier.point)
            if tonumber(tier.state) == RewardState.Doing and score > point then
                tier.state = RewardState.Complete
            end
            if self:isGiftBuy() and tonumber(tier.payState) == RewardState.Doing and score > point then
                tier.payState = RewardState.Complete
            end
        end
    end
    gNotifierCenter:trigger("GreenServerCardView_refresh", self.m_data)
    self:pushUpdateTipCountMsg(true)
end

function GreenServerWeekCardController:getData()
    return self.m_data
end

function GreenServerWeekCardController:pushUpdateTipCountMsg(updMain)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GreenServerWeekCardController"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    if updMain then
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT_MAIN)
    end
end

function GreenServerWeekCardController:purge()
    _instance = nil
end

function GreenServerWeekCardController:getActivityId()
    return self.m_activityId
end

function GreenServerWeekCardController:getCardType()
    return CardType.WeekCard
end

function GreenServerWeekCardController:getSpriteFrames()
    local frames = {}
    frames.bg = "greenCard_huodongtu_erji_zhouka.png"
    frames.cardIcon = "greenCard_icon_zhouka.png"
    frames.payBg = "greenCard_huodongtu_sanji_zhouka.png"

    return frames
end

function GreenServerWeekCardController:getScrore()
    return self.m_data.score or 0
end

function GreenServerWeekCardController:getGiftItemList()
    local itemStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_activityId, "para1")
    if string.isNilOrEmpty(itemStr) then
        return {}
    end
    local vec1 = string.split(itemStr, "|")
    local arr = {}
    for _, str in ipairs(vec1) do
        local vec2 = string.split(str, ";")
        if #vec2 == 2 then
            local t = {}
            t.type = "7"
            t.value = {}
            t.value.id = vec2[1]
            t.value.num = vec2[2]
            table.insert(arr, t)
        end
    end
    return arr
end

function GreenServerWeekCardController:isGiftBuy()
    return self.m_data.isPay == "1"
end

function GreenServerWeekCardController:getAllItemList()
    local t = {}
    local tiers = self.m_data and self.m_data.rewardTiers or {}
    local isPay = self.m_data.isPay == "1"
    for _, tier in ipairs(tiers) do
        if tier.reward and tonumber(tier.state) ~= RewardState.Received then
            local rewards = GlobalData:call("getCachedRewardData", tostring(tier.reward))
            local rewardData = arrayToLuaTable(rewards)
            if rewardData then
                for _, itemData in ipairs(rewardData) do
                    local id = itemData.value.id
                    local num = tonumber(itemData.value.num)
                    if not t[id] then
                        t[id] = itemData
                    else
                        t[id].value.num = tostring(tonumber(t[id].value.num) + num)
                    end
                end
            end
        end
        if tier.payReward and tonumber(tier.payState) ~= RewardState.Received then
            local rewards = GlobalData:call("getCachedRewardData", tostring(tier.payReward))
            local rewardData = arrayToLuaTable(rewards)
            if rewardData then
                for _, itemData in ipairs(rewardData) do
                    local id = itemData.value.id
                    local num = tonumber(itemData.value.num)
                    if not t[id] then
                        t[id] = itemData
                    else
                        t[id].value.num = tostring(tonumber(t[id].value.num) + num)
                    end
                end
            end
        end
    end

    local giftArr = self:getGiftItemList()
    for _, item in ipairs(giftArr) do
        local itemId = item.value.id
        local num = tonumber(item.value.num)
        if not t[itemId] then
            t[itemId] = item
        else
            t[itemId].value.num = tostring(tonumber(t[itemId].value.num) + num)
        end
    end

    local arr = {}
    for _, v in pairs(t) do
        table.insert(arr, v)
    end
    return arr
end

function GreenServerWeekCardController:getCanReceiveItemList()
    local t = {}
    local tiers = self.m_data and self.m_data.rewardTiers or {}
    local isPay = self.m_data.isPay == "1"
    for _, tier in ipairs(tiers) do
        if tonumber(tier.state) == RewardState.Complete and tier.reward then
            local rewards = GlobalData:call("getCachedRewardData", tostring(tier.reward))
            local rewardData = arrayToLuaTable(rewards)
            if rewardData then
                for _, itemData in ipairs(rewardData) do
                    local id = itemData.value.id
                    local num = tonumber(itemData.value.num)
                    if not t[id] then
                        t[id] = itemData
                    else
                        t[id].value.num = tostring(tonumber(t[id].value.num) + num)
                    end
                end
            end
        end
        local score = tonumber(self.m_data.score) or 0
        local point = tonumber(tier.point) or 0
        if score >= point and tier.payReward then
            local rewards = GlobalData:call("getCachedRewardData", tostring(tier.payReward))
            local rewardData = arrayToLuaTable(rewards)
            if rewardData then
                for _, itemData in ipairs(rewardData) do
                    local id = itemData.value.id
                    local num = tonumber(itemData.value.num)
                    if not t[id] then
                        t[id] = itemData
                    else
                        t[id].value.num = tostring(tonumber(t[id].value.num) + num)
                    end
                end
            end
        end
    end

    local giftArr = self:getGiftItemList()
    for _, item in ipairs(giftArr) do
        local itemId = item.value.id
        local num = tonumber(item.value.num)
        if not t[itemId] then
            t[itemId] = item
        else
            t[itemId].value.num = tostring(tonumber(t[itemId].value.num) + num)
        end
    end

    local arr = {}
    for _, v in pairs(t) do
        table.insert(arr, v)
    end
    return arr
end

function GreenServerWeekCardController:getScore()
    return self.m_data.score or 0
end


return GreenServerWeekCardController
