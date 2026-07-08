-- 嘉年华页面buff文本cell
local CivilizationCelebrationBuffDesCell = class("CivilizationCelebrationBuffDesCell",
	function()
		return cc.Layer:create()
	end
)


function CivilizationCelebrationBuffDesCell:create(idx)
	local cell = CivilizationCelebrationBuffDesCell.new()
	Drequire("game.civilization.Carnival.CivilizationCelebrationBuffDesCell_ui"):create(cell)
	return cell
end

function CivilizationCelebrationBuffDesCell:refreshCell(data, idx)
	self.ui.m_lblDes:setString(data.txt)
	local color = cc.c3b(93, 207, 0)
	if data.isActive == false then
		color = cc.c3b(125, 125, 125)
	end
	self.ui.m_lblDes:setColor(color)	
end

function CivilizationCelebrationBuffDesCell:onEnter( ... )

end

function CivilizationCelebrationBuffDesCell:onExit( ... )

end

return CivilizationCelebrationBuffDesCell