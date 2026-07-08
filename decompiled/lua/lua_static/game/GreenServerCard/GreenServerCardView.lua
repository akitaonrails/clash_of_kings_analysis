-- 月卡/周卡
local GreenServerCardView = class("GreenServerCardView", cc.Node)

local RewardState = {
    Doing = 0, -- 进行中
    Complete = 1, -- 可领奖
    Reveived = 2, -- 已领取
}

local CardType = {
    WeekCard = 1, -- 周卡
    MonthCard = 2, -- 月卡
}

function GreenServerCardView:create(cardType, viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "GreenServerCard_face")
    local view = GreenServerCardView.new()
    Drequire("game.GreenServerCard.GreenServerCardView_ui"):create(view, 1, viewSize)
    if view:initView(cardType) == false then
        return nil
    end
    return view
end

function GreenServerCardView:onEnter()
    self.m_controller:reqUIData()
    gNotifierCenter:listen("GreenServerCardView_refresh", self.refreshUI, self)
    registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.refreshUI, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    self:scheduleUpdate()
end

function GreenServerCardView:onExit()
    gNotifierCenter:ignore("GreenServerCardView_refresh", self.refreshUI, self)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
    self:unscheduleUpdate()
end

function GreenServerCardView:scheduleUpdate()
    self:updateTime()
    self.m_entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime()
    end, 1, false))
end

function GreenServerCardView:unscheduleUpdate()
    if self.m_entry then
        self:getScheduler():unscheduleScriptEntry(self.m_entry)
        self.m_entry = nil
    end
end

function GreenServerCardView:initView(cardType)
    self.m_cardType = cardType
    self.m_controller = self:getController()

    if not self.m_controller then
        return false
    end

    self.ui.m_cardDes:setString(self.m_controller:getObjName())

    -- 只有周卡才展示m_tipBtn
    self.ui.m_tipBtn:setVisible(self.m_cardType == CardType.WeekCard)

    local frames = self.m_controller:getSpriteFrames()
    local spBg = CCLoadSprite:call("getSF", frames.bg)
    if spBg then
        self.ui.m_bg:setSpriteFrame(spBg)
    end

    local spIcon = CCLoadSprite:call("getSF", frames.cardIcon)
    if spIcon then
        self.ui.m_cardIcon:setSpriteFrame(spIcon)
    end

    self.m_payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_price, hideNodeName = "m_price", parent = self.ui, fontSize = 18})

    self.m_data = {}
    return true
end

function GreenServerCardView:getController()
    if self.m_cardType == CardType.WeekCard then
        return require("game.GreenServerCard.GreenServerWeekCardController").getInstance()
    elseif self.m_cardType == CardType.MonthCard then
        return require("game.GreenServerCard.GreenServerMonthCardController").getInstance()
    end
    return nil
end

function GreenServerCardView:refreshUI()
    local data = self.m_controller:getData()
    self.m_data = data
    self:getReward()

    -- 根据 giftId 判断是否已购买，控制折扣节点与价格显示
    self.m_giftId = data.gifts
    self.m_giftData = LiBaoController.getInstance():getGoldExchangeItemById(self.m_giftId)
    print("self.m_giftData", self.m_giftData)
    local isBuy = data.isPay == "1"
    self.m_isBuy = isBuy
    self.ui.m_discount:getParent():setVisible(not isBuy)
    if isBuy then
        self.ui.m_price:setString(getLang("169108"))
        if self.m_payButton then
            self.m_payButton:setString(getLang("169108"), false)
        end
        self.ui.m_buyBtn:setEnabled(false)
    else
        if self.m_giftData then
            local newPrice = LuaController:call("getDollarString", self.m_giftData.dollar, self.m_giftData.product_id)
            self.ui.m_price:setString(newPrice)
            if self.m_payButton then
                local bullionPrice = math.ceil(tonumber(self.m_giftData.dollar) or 0)
                self.m_payButton:setString(bullionPrice)
            end
            self.ui.m_discount:setString(tostring(self.m_giftData.percent) .. "%")
            self.ui.m_buyBtn:setEnabled(true)
        else
            self.ui.m_buyBtn:setEnabled(false)
        end
    end

    self:initGiftList()

    -- m_tableView 按 rewardTiers 刷新：按 point 升序
    local tiers = {}
    if data.rewardTiers then
        for _, tier in ipairs(data.rewardTiers) do
            tier.ctrl = self.m_controller
            table.insert(tiers, tier)
        end
        table.sort(tiers, function(a, b)
            return (tonumber(a.point) or 0) < (tonumber(b.point) or 0)
        end)
    end
    self.ui:setTableViewDataSource("m_tableView", tiers)
end

function GreenServerCardView:onClickTip()
    local view = Drequire("game.GreenServerCard.GreenServerCardTaskView"):create(self.m_controller)
    PopupViewController:addPopupView(view)
end

function GreenServerCardView:initGiftList()
    if self.m_scrollView then
        self.m_scrollView:getContainer():removeAllChildren()
    end

    self.m_scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_giftList:getContentSize()
    self.m_scrollView:setViewSize(viewSize)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setPosition(cc.p(0, 0))
    self.m_scrollView:setScale(1.0)
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_scrollView:setBounceable(false)
    self.ui.m_giftList:addChild(self.m_scrollView)

    local dataList = self.m_controller:getGiftItemList()

    local width = #dataList * 80
    if width < viewSize.width then
        width = viewSize.width
    end

    self.m_scrollView:setContentSize(cc.size(width, viewSize.height))

    for i = 1, #dataList do
        local node = self:createItemNode(dataList[i])
        node:setPosition(cc.p(75 * (i - 1) + 5, 10))
        self.m_scrollView:addChild(node)
    end
end

function GreenServerCardView:createItemNode(itemData)
    local isBuy = self.m_data and self.m_data.isPay == "1"
    local gotIcon = isBuy and "ICON_duihao.png" or nil
    return utils.createRewardItemNode(itemData, 60, 15, gotIcon)
end

function GreenServerCardView:onClickPopBuy()
    if not self.m_data or not self.m_giftId or self.m_isBuy then
        return
    end
    local view = Drequire("game.GreenServerCard.GreenServerCardShowPayView"):create(self.m_controller, self.m_giftId)
    PopupViewController:addPopupView(view)
end

function GreenServerCardView:onClickBuy()
    self.ui.m_buyBtn:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.m_giftId)
end

function GreenServerCardView:paySuccess()
    self.m_controller:reqUIData()
end

function GreenServerCardView:getReward()
    local tiers = self.m_data and self.m_data.rewardTiers or {}
    local list = {}
    for _, tier in ipairs(tiers) do
        if tier.reward and not GlobalData:call("getCachedRewardData", tostring(tier.reward)) then
            table.insert(list, tostring(tier.reward))
        end
        if tier.payReward and not GlobalData:call("getCachedRewardData", tostring(tier.payReward)) then
            table.insert(list, tostring(tier.payReward))
        end
    end
    if #list > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
end

function GreenServerCardView:updateTime()
    local now = getTimeStamp() or 0
    local endTime = math.floor((tonumber(self.m_data and self.m_data.endTime) or 0) / 1000)
    local remain = endTime - now
    if remain <= 0 then 
        self.ui.m_time:setString("00:00:00")
        self.m_controller:reqUIData()
    else
        self.ui.m_time:setString(CC_SECTOA(remain))
    end
end

return GreenServerCardView
