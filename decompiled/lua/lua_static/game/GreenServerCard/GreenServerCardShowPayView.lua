-- 月卡/周卡购买弹窗
local GreenServerCardShowPayView = class("GreenServerCardShowPayView", PopupBaseView)

function GreenServerCardShowPayView:create(ctrl, giftId)
    local view = GreenServerCardShowPayView.new()
    Drequire("game.GreenServerCard.GreenServerCardShowPayView_ui"):create(view, 0)
    if view:initView(ctrl, giftId) then
        return view
    end
end

function GreenServerCardShowPayView:onEnter()
    registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
end

function GreenServerCardShowPayView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function GreenServerCardShowPayView:paySuccess()
    self:closeSelf()
end

function GreenServerCardShowPayView:initView(ctrl, giftId)
    self.m_ctrl = ctrl
    self.m_giftId = giftId
    self.m_giftData = LiBaoController.getInstance():getGoldExchangeItemById(giftId)
    if not self.m_giftData then
        return false
    end

    self.ui.m_titleLabel:setString(self.m_ctrl:getObjName())

    local frames = self.m_ctrl:getSpriteFrames()
    local spBg = CCLoadSprite:call("getSF", frames.payBg)
    if spBg then
        self.ui.m_bg:setSpriteFrame(spBg)
    end

    self.m_payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_price, hideNodeName = "m_price", parent = self.ui, fontSize = 18})

    if self.m_ctrl:isGiftBuy() then
        self.ui.m_discountNode:setVisible(false)
    else
        self.ui.m_discountNode:setVisible(true)
        local newPrice = LuaController:call("getDollarString", self.m_giftData.dollar, self.m_giftData.product_id)
        self.ui.m_price:setString(newPrice)

        if self.m_payButton then
            local bullionPrice = math.ceil(tonumber(self.m_giftData.dollar or 0))
            self.m_payButton:setString(bullionPrice)
        end
        self.ui.m_discount:setString(tostring(self.m_giftData.percent).."%")
    end

    self:initListNode1()
    self:initListNode2()

    return true
end

function GreenServerCardShowPayView:initListNode1()
    self.m_dataList1 = self.m_ctrl:getAllItemList()
    local viewSize = self.ui.m_listNode1:getContentSize()

    self.m_scrollView1 = cc.ScrollView:create()
    self.m_scrollView1:setViewSize(viewSize)
    self.m_scrollView1:ignoreAnchorPointForPosition(true)
    self.m_scrollView1:setPosition(cc.p(0, 0))
    self.m_scrollView1:setScale(1.0)
    self.m_scrollView1:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_scrollView1:setBounceable(false)
    self.ui.m_listNode1:addChild(self.m_scrollView1)

    local itemWidth = 100
    local totalWidth = #self.m_dataList1 * itemWidth
    if totalWidth < viewSize.width then
        self.m_scrollView1:setContentSize(cc.size(viewSize.width, viewSize.height))
        local startX = (viewSize.width - totalWidth) / 2
        for i = 1, #self.m_dataList1 do
            local node = self:createItemNode(self.m_dataList1[i])
            node:setPosition(cc.p(startX + (i - 1) * itemWidth, 10))
            self.m_scrollView1:addChild(node)
        end
    else
        self.m_scrollView1:setContentSize(cc.size(totalWidth, viewSize.height))
        for i = 1, #self.m_dataList1 do
            local node = self:createItemNode(self.m_dataList1[i])
            node:setPosition(cc.p(itemWidth * (i - 1) + 10, 10))
            self.m_scrollView1:addChild(node)
        end
    end
end

function GreenServerCardShowPayView:initListNode2()
    self.m_dataList2 = self.m_ctrl:getCanReceiveItemList()
    local viewSize = self.ui.m_listNode2:getContentSize()

    self.m_scrollView2 = cc.ScrollView:create()
    self.m_scrollView2:setViewSize(viewSize)
    self.m_scrollView2:ignoreAnchorPointForPosition(true)
    self.m_scrollView2:setPosition(cc.p(0, 0))
    self.m_scrollView2:setScale(1.0)
    self.m_scrollView2:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.m_scrollView2:setBounceable(false)
    self.ui.m_listNode2:addChild(self.m_scrollView2)

    local itemWidth = 100
    local totalWidth = #self.m_dataList2 * itemWidth
    if totalWidth < viewSize.width then
        self.m_scrollView2:setContentSize(cc.size(viewSize.width, viewSize.height))
        local startX = (viewSize.width - totalWidth) / 2
        for i = 1, #self.m_dataList2 do
            local node = self:createItemNode(self.m_dataList2[i])
            node:setPosition(cc.p(startX + (i - 1) * itemWidth, 10))
            self.m_scrollView2:addChild(node)
        end
    else
        self.m_scrollView2:setContentSize(cc.size(totalWidth, viewSize.height))
        for i = 1, #self.m_dataList2 do
            local node = self:createItemNode(self.m_dataList2[i])
            node:setPosition(cc.p(itemWidth * (i - 1) + 10, 10))
            self.m_scrollView2:addChild(node)
        end
    end
end

function GreenServerCardShowPayView:createItemNode(itemData)
    return utils.createRewardItemNode(itemData, 80, 18)
end

function GreenServerCardShowPayView:onClickBuy()
    self.ui.m_buyBtn:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.m_giftId)
end

function GreenServerCardShowPayView:onCloseButtonClick()
    self:closeSelf()
end

return GreenServerCardShowPayView
