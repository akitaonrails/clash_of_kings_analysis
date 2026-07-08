local GreenServerBp2026ShowPayView = class("GreenServerBp2026ShowPayView", PopupBaseView)
local GreenServerBp2026Controller = require("game.GreenServerNewBp.GreenServerBp2026Controller").getInstance()
local Utils = Drequire('game.formationTrain.utils.Utils')

function GreenServerBp2026ShowPayView:create()
	local view = GreenServerBp2026ShowPayView.new()
    Drequire("game.GreenServerNewBp.GreenServerNewBpShowPayView_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function GreenServerBp2026ShowPayView:onEnter()
    registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)

end

function GreenServerBp2026ShowPayView:onExit()
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function GreenServerBp2026ShowPayView:paySuccess()
    self:closeSelf()
end

function GreenServerBp2026ShowPayView:initView()
    self.m_payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.ui.m_price ,hideNodeName = "m_price", parent = self.ui,fontSize = 18})

    self.m_giftId = GreenServerBp2026Controller:getGiftId()
    self.m_giftData = LiBaoController.getInstance():getGoldExchangeItemById(self.m_giftId)
    self.ui.m_titleLabel:setString(getLang(GreenServerBp2026Controller:getGiftPackName()))

    if GreenServerBp2026Controller:isGiftBuy() then
        self.ui.m_discountNode:setVisible(false)
    else
        if not self.m_giftData then
            return false
        end
        self.ui.m_discountNode:setVisible(true)
        local newPrice = LuaController:call("getDollarString", self.m_giftData.dollar, self.m_giftData.product_id)
        self.ui.m_price:setString(newPrice)
        --CCCommonUtilsForLua:setButtonTitle(self.ui.m_buyBtn, newPrice)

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

function GreenServerBp2026ShowPayView:initListNode1()
    self.m_dataList1 = GreenServerBp2026Controller:getAllItemList()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex1(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView1(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell1(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable1(tab, idx) end

    local params = {
        parent = self.ui.m_listNode1,
        owner = self, 
        delegate = delegate
    }

	self.m_gridView1 = Utils.createMultiColTableViewWithDelegate(params)
    self.m_gridView1:reloadData()
end

function GreenServerBp2026ShowPayView:gridAtIndex1(tab, idx)
	local dataIdx = idx+1
	if dataIdx ># self.m_dataList1 then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = self:createItemNode(self.m_dataList1[dataIdx])
    else
        self:refreshItemNode(cell, self.m_dataList1[dataIdx])
	end
	return cell
end

function GreenServerBp2026ShowPayView:numberOfCellsInTableView1(tab)
	return math.ceil(#self.m_dataList1 / 5)
end

function GreenServerBp2026ShowPayView:numberOfGridsInCell1(tab)
	return 5
end

function GreenServerBp2026ShowPayView:gridSizeForTable1(tab, idx)
	return 100, 100
end


function GreenServerBp2026ShowPayView:initListNode2()
    self.m_dataList2 = GreenServerBp2026Controller:getCanReceiveItemList()
    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex2(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView2(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell2(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable2(tab, idx) end

    local params = {
        parent = self.ui.m_listNode2,
        owner = self, 
        delegate = delegate
    }

	self.m_gridView2 = Utils.createMultiColTableViewWithDelegate(params)
    self.m_gridView2:reloadData()
end

function GreenServerBp2026ShowPayView:gridAtIndex2(tab, idx)
	local dataIdx = idx+1
	if dataIdx ># self.m_dataList2 then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = self:createItemNode(self.m_dataList2[dataIdx])
    else
        self:refreshItemNode(cell, self.m_dataList2[dataIdx])
	end
	return cell
end

function GreenServerBp2026ShowPayView:numberOfCellsInTableView2(tab)
	return math.ceil(#self.m_dataList2 / 5)
end

function GreenServerBp2026ShowPayView:numberOfGridsInCell2(tab)
	return 5
end

function GreenServerBp2026ShowPayView:gridSizeForTable2(tab, idx)
	return 100, 100
end

function GreenServerBp2026ShowPayView:createItemNode(itemData)
    local iconCellWidth = 80
    local baseNode = cc.Node:create()
    local nodeSize = cc.size(iconCellWidth, iconCellWidth)
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    itemkuang:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)
    -- 物品node
    local iconNode = cc.Node:create()
    iconNode:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    iconNode:setTag(2)
    baseNode:addChild(iconNode)
    local bg = CCLoadSprite:call("createScale9Sprite", "frame_03.png")
    bg:setAnchorPoint(cc.p(0, 0))
    bg:setContentSize(cc.size(176, 22))
    local scale = iconCellWidth / bg:getContentSize().width
    bg:setScaleX(-scale)
    bg:setPosition(cc.p(nodeSize.width, 0))
    -- bg:setFlipX(true)
    baseNode:addChild(bg)
    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(nodeSize.width-5, 2))
    numLabel:setAnchorPoint(cc.p(1, 0))
    numLabel:setTag(4)
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createRewardItemInfo(itemData, iconNode, 75, nil, numLabel, nil, true)
    --baseNode:setScale(0.84)
    local headBG2 = CCLoadSprite:createSprite("BG_zhuangbeiwaikuang.png")
    headBG2:setScale(0.8)
    headBG2:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(headBG2)
    
    return baseNode
end

function GreenServerBp2026ShowPayView:refreshItemNode(node, reward)
    local iconNode = node:getChildByTag(2)
    local numLabel = node:getChildByTag(4)
    LibaoCommonFunc.createRewardItemInfo(reward, iconNode, 75, nil, numLabel, nil, true)
end

function GreenServerBp2026ShowPayView:onClickBuy()
    self.ui.m_buyBtn:setEnabled(false)
    LiBaoController.getInstance():callPayment(self.m_giftId)
end

function GreenServerBp2026ShowPayView:onCloseButtonClick()
    self:closeSelf()
end


return GreenServerBp2026ShowPayView