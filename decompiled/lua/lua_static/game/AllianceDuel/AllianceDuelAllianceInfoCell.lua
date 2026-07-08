local AllianceDuelAllianceInfoCell = class("AllianceDuelAllianceInfoCell",
	function()
		return cc.Layer:create()
	end
)


function AllianceDuelAllianceInfoCell:create(idx)
	local cell = AllianceDuelAllianceInfoCell.new()
	Drequire("game.AllianceDuel.AllianceDuelAllianceInfoCell_ui"):create(cell)
	return cell
end

function AllianceDuelAllianceInfoCell:refreshCell(data, idx)
	self.ui.m_sprBg:setVisible(idx%2 ~= 0)
	self.ui.m_desLabel1:setString(getLang(data.dialog))
	self.ui.m_desLabel2:setString(data.has .. "/" .. data.total)
	if data.has == "0" and data.total == "0" then
		self.ui.m_spr1:setVisible(false)
		self.ui.m_spr2:setVisible(false)
	else
		if tonumber(data.has) >= tonumber(data.total) then
			self.ui.m_desLabel2:setColor(cc.c3b(44,189,10))
			self.ui.m_spr1:setVisible(true)
			self.ui.m_spr2:setVisible(false)
		else
			self.ui.m_desLabel2:setColor(cc.c3b(255,35,35))
			self.ui.m_spr2:setVisible(true)
			self.ui.m_spr1:setVisible(false)
		end
	end
end

function AllianceDuelAllianceInfoCell:onEnter( ... )

end

function AllianceDuelAllianceInfoCell:onExit( ... )

end

return AllianceDuelAllianceInfoCell