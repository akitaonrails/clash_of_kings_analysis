local NationalWarBuildingOccupyRecordCell = class("NationalWarBuildingOccupyRecordCell",
	function()
		return cc.Layer:create()
	end
)


function NationalWarBuildingOccupyRecordCell:create(idx)
	local cell = NationalWarBuildingOccupyRecordCell.new()
	Drequire("game.NationalWar.NationalWarBuildingOccupyRecordCell_ui"):create(cell)
	return cell
end

function NationalWarBuildingOccupyRecordCell:refreshCell(data, idx)
    local time = tonumber(data.startTime) / 1000
    local endDate = CCCommonUtilsForLua:call("timeStampToYMD", time)
	self.ui.m_desLabel1:setString(endDate)
	local name = data.name
	local abbr = data.allianceAbbr
	local serverId = data.serverId
    self.ui.m_desLabel2:setString(getLang("9200855", "#" .. tostring(serverId) , "(" .. abbr .. ")", name))
end

function NationalWarBuildingOccupyRecordCell:onEnter( ... )

end

function NationalWarBuildingOccupyRecordCell:onExit( ... )

end

return NationalWarBuildingOccupyRecordCell