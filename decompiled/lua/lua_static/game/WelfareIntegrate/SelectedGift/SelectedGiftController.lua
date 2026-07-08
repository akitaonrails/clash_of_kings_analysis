-- 臻选心意礼57767
local SelectedGiftController = class("SelectedGiftController")
local _instance = nil
function SelectedGiftController.getInstance()
    if not _instance then
        _instance = SelectedGiftController.new()
    end
    return _instance
end

function SelectedGiftController:ctor()
    self.activityId = "57767"
    self:initData()
    --监听消息
    registerScriptObserver(self, self.onPaymentBack, PAYMENT_COMMAND_RETURN)
end

function SelectedGiftController:initData()
    self.m_packList = {} -- 礼包信息list
    self.m_giftRewardList = {} -- 礼包奖励list
    self.m_choiceRewardList = {} -- 选择奖励list
    self.m_giftReward = {} -- 购买礼包的奖励
    self.m_giftId = 0 -- 购买礼包的id
end

function SelectedGiftController:getActId()
    return self.activityId
end

-- 入口处红点提示
function SelectedGiftController:getIconRedVisible()
    local count = self:getTipsCount()
    return count > 0
end

function SelectedGiftController:checkIcon()
    if self:checkOpen() then
        self:tryCreateIcon()
    end
end

function SelectedGiftController:getIconConfig()
    return {iconName = "game.WelfareIntegrate.SelectedGift.SelectedGiftIcon", iconType = 6, order = 2}
end

function SelectedGiftController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function SelectedGiftController:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end

-- 必须实现的函数，按钮显示
function SelectedGiftController:checkOpen()
    if isCrossServerNow() then
        return false
    end
    if not CCCommonUtilsForLua:isFunOpenByKey("select_gift") then
        return false
    end
    -- 判断城堡等级
    local castle_level = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "para1")
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv < atoi(castle_level) then
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    if not self.isRequest then
        self.isRequest = true
        self:reqData()
    end
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function SelectedGiftController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function SelectedGiftController:createView(viewSize, fromType)
    local view = Drequire("game.WelfareIntegrate.SelectedGift.SelectedGiftView"):create(self.activityId, viewSize, fromType)
    return view
end

-- 必须实现的函数：名字
function SelectedGiftController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId .. ""
    end
end

-- 必须实现的函数:图片
function SelectedGiftController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "SelectedGift_face")
    local icon = "selectedGift_rukou.png"
    local scale = 1
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
        tpic:setScale(scale)
    end
    return tpic
end


function SelectedGiftController:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    local count = 0
    return count
end

function SelectedGiftController:pushUpdateTipCountMsg()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("SelectedGiftController"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    CCSafeNotificationCenter:postNotification(MSG_UPDATE_TIP_COUNT_MAIN)
    CCSafeNotificationCenter:postNotification("MSG_SELECTGIFT_REDPT")
end

function SelectedGiftController:showPopView()
    if not self:checkOpen() then
        LuaController:flyHint("", "", getLang("52512583"))
        return
    end
    if DynamicResourceController2:call("checkDynamicResource", "SelectedGift_face") == false then
        LuaController:flyHint("", "", getLang("E100091"))
        return
    end
    local view = Drequire("game.WelfareIntegrate.SelectedGift.SelectedGiftView"):create()
    PopupViewController:addPopupInView(view)
end
-- 请求礼包数据
function SelectedGiftController:reqData()
    local params = {}
    utils.requestServer("select_gift.info",params,nil,function(tbl)
        self:parseData(tbl)
        CCSafeNotificationCenter:postNotification("MSG_SELECTGIFT_DATABACK")
    end)
end

-- 领取奖励
function SelectedGiftController:reqGetReward()
    local rewardsStr = self:getGiftRewardStr()
    -- local rewardsStr = "1;36013657;1|2;36013696;2|3;36006801;10|4;36013620;9|5;36006801;10|6;36013657;3"
    local params = {{"exchangeId", CCString:create(self.m_giftId)},{"rewards", CCString:create(rewardsStr)}}
    utils.requestServer("select_gift.reward",params,nil,function(tbl)
        -- if tbl.rewards then
        --     createTableFlyReward(tbl.rewards)
        -- end
        -- self:parseRewardData(tbl)
        -- CCSafeNotificationCenter:postNotification("MSG_SELECTGIFT_REWARDGETED")
    end)
end

function SelectedGiftController:parseData(tbl)
    self.m_packList = {}
    self.m_giftRewardList = {}
    if tbl.packList then
        self.m_packList = tbl.packList
    end
    if tbl.selectGiftChoiceRewards then
        local list = tbl.selectGiftChoiceRewards
        local newList = {}
        for index, value in ipairs(list) do
            local rewards = value.rewards
            local lastRewards = {}
            if rewards and rewards ~= "" then
                local rewardList = string.split(rewards, "|")
                for k, v in ipairs(rewardList) do
                    local reward = string.split(v, ";")
                    lastRewards[k] = {itemId = reward[2], num = reward[3]}
                end
            end
            value.rewardList = {}
            for k, v in ipairs(value.slots) do
                if v.slotType == "0" then
                    value.rewardList[k] = v.options[1]
                else
                    if lastRewards[k] then
                        value.rewardList[k] = lastRewards[k]
                    else
                        value.rewardList[k] = {itemId = "0", num = "0"}
                    end
                end
            end
            newList[value.exchangeId] = value
        end
        self.m_giftRewardList = newList
    end
    self:sortListByOrder()
end

function SelectedGiftController:parseRewardData(tbl)
    for index, value in ipairs(self.m_packList) do
        if value.exchangeId == self.m_giftId then
            value.buyTimes = value.buyTimes + 1 -- 客户端自己维护购买次数，重进界面刷新
            break
        end
    end
    self:sortListByOrder()
end

function SelectedGiftController:sortListByOrder()
    table.sort(self.m_packList, function (a,b)
        if atoi(a.limitTimes) - atoi(a.buyTimes) <= 0 then
            a.order = atoi(a.order) + 10000
        end
        if atoi(b.limitTimes) - atoi(b.buyTimes) <= 0 then
            b.order = atoi(b.order) + 10000
        end
        return atoi(a.order) < atoi(b.order)
    end)
end

function SelectedGiftController:getPackList()
    return self.m_packList or {}
end

function SelectedGiftController:getGiftRewardList()
    return self.m_giftRewardList or {}
end
-- 设置自选奖励数据 giftId 礼包ID,itemIndex 点击道具下标,chooseIndex 选择奖励下标
function SelectedGiftController:setChooseReward(giftId,itemIndex,chooseIndex)
    if not self.m_giftRewardList[giftId] then return end
    self.m_giftRewardList[giftId].rewardList[itemIndex] = self.m_giftRewardList[giftId].slots[itemIndex].options[chooseIndex]
    self:saveBuyGiftReward(giftId)
end
-- 自选道具都选上才能购买
function SelectedGiftController:getIsCanByGift(giftId)
    local canBuy = true
    local rewardList = self.m_giftRewardList[giftId].rewardList
    for index, reward in ipairs(rewardList) do
        if reward.itemId == "0" or reward.num == "0" then
            canBuy = false
            break
        end
    end
    return canBuy
end

function SelectedGiftController:saveBuyGiftReward(giftId)
    self.m_giftId = giftId
    self.m_giftReward = {}
    if not self.m_giftRewardList[giftId] then return end
    self.m_giftReward = self.m_giftRewardList[giftId].rewardList
end

function SelectedGiftController:getGiftRewardStr()
    local rewards = {}
    for index, reward in ipairs(self.m_giftReward or {}) do
        if reward and reward.itemId and reward.num then
            rewards[#rewards + 1] = index .. ";" .. reward.itemId .. ";" .. reward.num
        end
    end
    return table.concat(rewards, "|")
end

function SelectedGiftController:onPaymentBack()
    if not self:checkOpen() then
        return
    end
    self:reqData()
end

function SelectedGiftController:purge()
    self.isRequest = false
    _instance = nil
end

return SelectedGiftController
