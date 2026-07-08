local DragonInfoNewCell = class("DragonInfoNewCell", function()
        return cc.Layer:create()
    end
)
DragonInfoNewCell.__index = DragonInfoNewCell

function DragonInfoNewCell:create(idx)
	local cell = DragonInfoNewCell.new()
	Drequire("game.NewDragon.DragonInfoNewCell_ui"):create(cell)
	return cell 
end

function DragonInfoNewCell:refreshCell( info, idx )
	self.m_info = info 
	self.ui.m_valueLabel:setString(self.m_info.dialog)
	self.ui.m_numLabel:setString(tostring(self.m_info.num))
	if self.m_info.plusValue == nil or self.m_info.plusValue == "0" then 
		return 
	end
	self.ui.m_plusLabel:setString("+" .. self.m_info.plusValue)

end

function DragonInfoNewCell:onEnter()
end

function DragonInfoNewCell:onExit()
end
return DragonInfoNewCell