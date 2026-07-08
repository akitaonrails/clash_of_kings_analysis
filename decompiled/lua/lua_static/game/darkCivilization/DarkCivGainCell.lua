-- @Author: yanwei
-- @Date:   2019-11-26 15:24:47
-- @Last Modified by:   yanwei
-- @Last Modified time: 2019-11-28 10:15:29
local DarkCivGainCell = class("DarkCivGainCell", function ( ) 
	return CCTableViewCell:new() 
end)

function DarkCivGainCell:create()
	local cell = DarkCivGainCell.new()
    Drequire("game.darkCivilization.DarkCivGainCell_ui"):create(cell)
    return cell	
end
	
function DarkCivGainCell:ctor()
	
end

function DarkCivGainCell:refreshCell(info , idx)
	self.data = info
	self.idx = idx
	self.ui.m_lblGain:setString(getLang(info.dialog, info.value))
end

return DarkCivGainCell