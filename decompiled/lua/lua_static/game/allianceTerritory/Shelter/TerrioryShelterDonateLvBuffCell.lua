-- 联盟庇护所捐兵等级buffcell
local TerrioryShelterDonateLvBuffCell = class("TerrioryShelterDonateLvBuffCell",
	function()
		return cc.Layer:create()
	end
)


function TerrioryShelterDonateLvBuffCell:create(idx)
	local cell = TerrioryShelterDonateLvBuffCell.new()
	Drequire("game.allianceTerritory.Shelter.TerrioryShelterDonateLvBuffCell_ui"):create(cell)
	self.atCtrl = require("game.allianceTerritory.AllianceTerritoryController").getInstance()
	return cell
end

function TerrioryShelterDonateLvBuffCell:refreshCell(data, idx)
	self.ui.m_desLabel1:setString(self.atCtrl:getShelterDonateBuffDes(data.id or "", data.lv))
	self.ui.m_desLabel1:setColor(atoi(data.lv) <= atoi(data.nowLv) and cc.c3b(255, 226, 65) or cc.c3b(205, 191, 156))
end

function TerrioryShelterDonateLvBuffCell:onEnter( ... )

end

function TerrioryShelterDonateLvBuffCell:onExit( ... )

end

return TerrioryShelterDonateLvBuffCell