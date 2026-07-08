local MAFQuizRewardCell = class("MAFQuizRewardCell", function()
	return cc.Layer:create()
end)

function MAFQuizRewardCell:create()
	local view = MAFQuizRewardCell.new()
	Drequire("game.activity.MidAutumnFestival.MAFQuizRewardCell_ui"):create(view, 0)
	return view
end

function MAFQuizRewardCell:refreshCell(info, idx)
	self.ui.m_iconSpNode:removeAllChildren()
	self.ui.m_iconNumLabel:setString("")
	if info.quiz then 
		local itemData = {}
		itemData.type = 0
		itemData.itemId = info.itemId
		itemData.desScale = 1
		itemData.num = 1
		LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconSpNode, 76, nil, nil, nil, true)
		self.ui.m_numSpr:setVisible(false)
	else
		LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconSpNode, 76, nil, self.ui.m_iconNumLabel, nil, true)
	end
end

return MAFQuizRewardCell