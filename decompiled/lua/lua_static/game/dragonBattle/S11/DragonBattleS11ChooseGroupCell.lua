-- 巨龙s11选时间cell
local DragonBattleS11ChooseGroupCell = class("DragonBattleS11ChooseGroupCell",
	function()
		return cc.Layer:create()
	end
)

function DragonBattleS11ChooseGroupCell:create(idx)
	local cell = DragonBattleS11ChooseGroupCell.new()
	Drequire("game.dragonBattle.S11.DragonBattleS11ChooseGroupCell_ui"):create(cell)
	return cell
end

function DragonBattleS11ChooseGroupCell:refreshCell(data, idx)
	self.data = data
	self.idx = idx
	self.isChooseArr = data.isChooseArr or {} -- 1 已选择  0 未选择
	local rowIdx = data.rowIdx
	for index = 1, 3 do
		local isChoose = self.isChooseArr[index] == 1
		self.ui["m_btnChooseSpr"..index]:setVisible(isChoose)
		local k = (rowIdx-1)*3+index
		local txt = string.format( "%d:00-%d:00", (k-1)*2, k*2)
		self.ui["m_desLabel"..index]:setString(txt)
	end
end

function DragonBattleS11ChooseGroupCell:onClickChooseBtn(pSender, event)
	if self.data.fn then
		local tag = pSender:getTag()
		self.data.fn(tag)
	end
end

function DragonBattleS11ChooseGroupCell:onEnter( ... )

end

function DragonBattleS11ChooseGroupCell:onExit( ... )

end

return DragonBattleS11ChooseGroupCell