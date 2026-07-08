local TheHeavensLevelCell = class("TheHeavensLevelCell",
	function()
		return cc.Layer:create()
	end
)

function TheHeavensLevelCell:create(idx)
	local cell = TheHeavensLevelCell.new()
	Drequire("game.TheHeavens.TheHeavensLevelCell_ui"):create(cell)
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
	return cell
end

function TheHeavensLevelCell:refreshCell(info, idx)
	self.info = info
	self.ui.m_labelLevel:setString(info.level)
	self.ui.m_sprPass:setVisible(info.curLevel >= atoi(info.level))
	self.ui.m_sprCur:setVisible(info.curLevel == atoi(info.level))
	self.ui.m_sprProgress:setVisible(info.curLevel >= atoi(info.level))
	self.ui.m_nodeExt:setVisible(false)
	if info.specialItem ~= "" then
		self.ui.m_nodeExt:setVisible(true)
		local item = self.thCtrl:getCanChooseItem(info.specialItem, info.level)
		self.ui.m_nodeReward:removeAllChildren()
		local node = cc.Node:create()
        self.ui.m_nodeReward:addChild(node)
        local itemData = {}
        itemData.type = 0 --道具
        itemData.itemId = item.itemid
        itemData.num = item.num
        LibaoCommonFunc.createItemInfoShow(itemData, node, 65, nil, nil, nil, true)
	end
	
 end

function TheHeavensLevelCell:onEnter( ... )

end

function TheHeavensLevelCell:onExit( ... )

end

return TheHeavensLevelCell