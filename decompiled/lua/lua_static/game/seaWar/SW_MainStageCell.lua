-- 海战主界面子阶段cell
local SW_MainStageCell = class("SW_MainStageCell",
	function()
		return cc.Layer:create()
	end
)

function SW_MainStageCell:create(idx)
	local cell = SW_MainStageCell.new()
	Drequire("game.seaWar.SW_MainStageCell_ui"):create(cell)
	return cell
end

function SW_MainStageCell:refreshCell(data, idx)
	self.ui.m_labelTitle:setString(data.desc)
end

function SW_MainStageCell:onEnter( ... )

end

function SW_MainStageCell:onExit( ... )

end

return SW_MainStageCell