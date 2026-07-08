local CallFriendsRewardCell = class("CallFriendsRewardCell", function()
	return cc.Layer:create()
end)

function CallFriendsRewardCell:create()
	local view = CallFriendsRewardCell.new()
	Drequire("game.activity.CallFriends.CallFriendsRewardCell_ui"):create(view)
	view.orgPosy = view.ui.m_rwdNode:getPositionY()
	view.orgScale = view:getScale()
	return view
end

function CallFriendsRewardCell:refreshCell(info, idx)
	-- dump(info, "rewardCellInfo is ~~~~~~~~~~~~")
	self.ui.m_iconSpNode:removeAllChildren()
	self.ui.m_iconNumLabel:setString("")
	if info.quiz then 
		local itemData = {}
		itemData.type = 0
		itemData.itemId = info.itemId
		itemData.desScale = 1
		itemData.num = 1
		LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconSpNode, info.iconWidth, nil, nil, nil, true)
		self.ui.m_numSpr:setVisible(false)
	else
		self:setScale(info.scale or self.orgScale)
		self.ui.m_rwdNode:setPositionY(info.posy or self.orgPosy)
		LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconSpNode, info.iconWidth, nil, self.ui.m_iconNumLabel, nil, true)
	end
end

return CallFriendsRewardCell