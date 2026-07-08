local FestivalActivitiesWishCell = class("FestivalActivitiesWishCell", function()
	return cc.Layer:create()
end)

function FestivalActivitiesWishCell:create()
	local view = FestivalActivitiesWishCell.new()
	Drequire("game.FestivalActivities.FestivalActivitiesWishCell_ui"):create(view, 0)
	view.orgPosy = view.ui.m_rwdNode:getPositionY()
	view.orgScale = view:getScale()

	return view
end

function FestivalActivitiesWishCell:refreshCell(info, idx)
	self.ui.m_iconSpNode:removeAllChildren()
	self.m_data = info

	self.ui.m_iconSpNode:removeAllChildren()
	local itemData = {}
	itemData.type = 0
	itemData.itemId = info.m_info.itemId
	itemData.desScale = 1
	itemData.num = 1
	local myNum = 0

	if info.m_info.currId and info.m_info.currId ~= "" then
		local goodsNode = cc.Node:create()
		self.ui.m_nodePrice:removeAllChildren()
		self.ui.m_nodePrice:addChild(goodsNode)
		local itemData = {}
		itemData.type = 0 --道具
		itemData.itemId = info.m_info.currId
		itemData.desScale = 1
		itemData.num = 1
		LibaoCommonFunc.createItemInfoShow(itemData, goodsNode, 35, nil, nil, num, true)
		goodsNode:removeChildByTag(GOODS_BG_TAG)

		local toolInfo = ToolController:call("getToolInfoForLua", tonumber(info.m_info.currId))
		if toolInfo then
			myNum = toolInfo:call("getCNT")
		end
	end
	
	LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconSpNode, 55, nil, nil, nil, true)
	self.ui.m_iconSpNode:removeChildByTag(GOODS_BG_TAG)
	self.ui.m_lblNum:setString(info.m_info.alreadyBuyTimes.."/"..info.m_info.buyTimes)
	self.ui.m_btnExchange:setEnabled(info.m_info.alreadyBuyTimes < info.m_info.buyTimes and info.m_info.price <= myNum)
	self.ui.m_lblPrice:setString(info.m_info.price)

	
end

function FestivalActivitiesWishCell:onExchangeBtnClick()
	if self.m_data then
		CCSafeNotificationCenter:postNotification("MSG_MSG_FestivalActivitiesWish_BUY", CCString:create(self.m_data.m_info.targetId))
	end
end

return FestivalActivitiesWishCell