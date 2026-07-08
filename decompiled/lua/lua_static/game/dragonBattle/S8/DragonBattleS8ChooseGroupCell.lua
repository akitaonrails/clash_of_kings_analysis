-- 巨龙s8选时间cell
local DragonBattleS8ChooseGroupCell = class("DragonBattleS8ChooseGroupCell",
	function()
		return cc.Layer:create()
	end
)


function DragonBattleS8ChooseGroupCell:create(idx)
	local cell = DragonBattleS8ChooseGroupCell.new()
	Drequire("game.dragonBattle.S8.DragonBattleS8ChooseGroupCell_ui"):create(cell)
	return cell
end

function DragonBattleS8ChooseGroupCell:refreshCell(data, idx)
	self.data = data
	self.idx = idx
	self.isChoose = data.isChoose or 0 -- 1 已选择  0 未选择
	self.ui.m_sprYes:setVisible(self.isChoose ~= 0)
	self.ui.m_desLabel:setString(self.data.txt)
end

function DragonBattleS8ChooseGroupCell:onClickChooseBtn()
	if self.data.fn then
		self.data.fn()
	end
end

function DragonBattleS8ChooseGroupCell:onEnter( ... )

end

function DragonBattleS8ChooseGroupCell:onExit( ... )

end

return DragonBattleS8ChooseGroupCell