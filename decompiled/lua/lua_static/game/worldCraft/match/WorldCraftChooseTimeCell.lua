-- 选择时间cell
local WorldCraftChooseTimeCell = class("WorldCraftChooseTimeCell",
	function()
		return cc.Layer:create()
	end
)


function WorldCraftChooseTimeCell:create(idx)
	local cell = WorldCraftChooseTimeCell.new()
	Drequire("game.worldCraft.match.WorldCraftChooseTimeCell_ui"):create(cell)
	return cell
end

function WorldCraftChooseTimeCell:refreshCell(data, idx)
	self.data = data
	self.idx = idx
	self.isChoose = data.isChoose or 0 -- 1 已选择  0 未选择
	self.ui.m_sprYes:setVisible(self.isChoose ~= 0)
	self.ui.m_desLabel:setString(self.data.txt)
end

function WorldCraftChooseTimeCell:onClickChooseBtn()
	if self.data.fn then
		self.data.fn()
	end
end

function WorldCraftChooseTimeCell:onEnter( ... )

end

function WorldCraftChooseTimeCell:onExit( ... )

end

return WorldCraftChooseTimeCell