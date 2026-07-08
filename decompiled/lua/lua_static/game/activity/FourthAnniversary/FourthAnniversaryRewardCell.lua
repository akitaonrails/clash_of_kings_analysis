local FourthAnniversaryRewardCell = class("FourthAnniversaryRewardCell", function()
	return cc.Layer:create()
end)

function FourthAnniversaryRewardCell:create()
	local view = FourthAnniversaryRewardCell.new()
	Drequire("game.activity.FourthAnniversary.FourthAnniversaryRewardCell_ui"):create(view, 0)
	return view
end

function FourthAnniversaryRewardCell:refreshCell(info, idx)
	self.ui.m_iconSpNode:removeAllChildren()
	self.ui.m_iconNumLabel:setString("")
	LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconSpNode, 76, nil, self.ui.m_iconNumLabel, nil, true)
end

return FourthAnniversaryRewardCell