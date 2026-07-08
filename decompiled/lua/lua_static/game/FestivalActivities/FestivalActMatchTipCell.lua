---凯旋巡礼 buff提示cell

local FestivalActMatchTipCell = class("FestivalActMatchTipCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)

function FestivalActMatchTipCell:create()
	local cell = FestivalActMatchTipCell.new()
    Drequire("game.FestivalActivities.FestivalActMatchTipCell_ui"):create(cell)
    return cell	
end
function FestivalActMatchTipCell:initNode( ... )
   return true
end
function FestivalActMatchTipCell:refreshCell(info , idx)
	self.ui.m_lb1:setString(getLang(info.dialogId))
    local desc = table.concat({"+",info.num,(info.percent == "1" and "%" or "")})
    self.ui.m_lb2:setString(desc)
end


return FestivalActMatchTipCell