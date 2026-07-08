--DragonTowerRewardIcon
local DragonTowerRewardIcon = class("DragonTowerRewardIcon", function()
	return CCTableViewCell:create()
end)

function DragonTowerRewardIcon:create()
	local view = DragonTowerRewardIcon.new()
	Drequire("game.dragonTower.DragonTowerRewardIcon_ui"):create(view, 0)
	return view
end

function DragonTowerRewardIcon:refreshCell(info, idx)
	self.ui.m_iconSpNode:removeAllChildren()
    self.ui.m_iconNumLabel:setString("")
    LibaoCommonFunc.createRewardItemInfo(info, self.ui.m_iconSpNode, 76, nil, self.ui.m_iconNumLabel, nil, true)
end

return DragonTowerRewardIcon