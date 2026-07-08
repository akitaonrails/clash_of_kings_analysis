-- 海战主界面信息详情界面 cell
local SW_MainInfoDetailCell = class("SW_MainInfoDetailCell",
	function()
		return cc.Layer:create()
	end
)

function SW_MainInfoDetailCell:create(idx)
	local cell = SW_MainInfoDetailCell.new()
	Drequire("game.seaWar.SW_MainInfoDetailCell_ui"):create(cell)
	return cell
end

function SW_MainInfoDetailCell:refreshCell(data, idx)
	local str = string.format("%d.  ", idx+1)
	if data.buff_type == "1" then
		str = str .. getLang(data.buff_dialog, string.format("%s%%", data.buff_num))
	else
		str = str .. getLang(data.buff_dialog, data.buff_num)
	end
	self.ui.m_desLabel:setString(str)
	if data.showType == 1 then
		local color = atoi(data.curPro) >= atoi(data.target) and cc.c3b(132,233,170) or cc.c3b(236,220,170)
		self.ui.m_desLabel:setColor(color)
	end
end

function SW_MainInfoDetailCell:onEnter( ... )

end

function SW_MainInfoDetailCell:onExit( ... )

end

return SW_MainInfoDetailCell