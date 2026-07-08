-- 兴趣cell
local AssociationFavoriteActListCell = class("AssociationFavoriteActListCell",
	function()
		return cc.Layer:create()
	end
)


function AssociationFavoriteActListCell:create(idx)
	local cell = AssociationFavoriteActListCell.new()
	Drequire("game.association.AssociationFavoriteActListCell_ui"):create(cell)
	return cell
end

function AssociationFavoriteActListCell:refreshCell(data, idx)
	self.data = data
	self.idx = idx
	self.showType = data.type or 0  -- 1 不可订阅  0 可订阅
	self.ui.m_sprFrameBg:setVisible(self.showType == 0)
	self.ui.m_btnChoose:setEnabled(self.showType == 0)
	self.isChoose = data.isChoose or 0 -- 1 已选择  0 未选择
	self.ui.m_sprYes:setVisible(self.isChoose ~= 0)
	self.ui.m_desLabel:setString(getLang(data.itemDialog))
end

function AssociationFavoriteActListCell:onClickChooseBtn()
	self.ui.m_sprYes:setVisible(not self.ui.m_sprYes:isVisible())
	if self.data.fn then
		self.data.fn()
	end
end

function AssociationFavoriteActListCell:onEnter( ... )

end

function AssociationFavoriteActListCell:onExit( ... )

end

return AssociationFavoriteActListCell