local FestivalActWriteLettersWriteCell = class("FestivalActWriteLettersWriteCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function FestivalActWriteLettersWriteCell:create()
	local cell = FestivalActWriteLettersWriteCell.new()
    Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersWriteCell_ui"):create(cell)
    return cell	
end
	
function FestivalActWriteLettersWriteCell:ctor()
	 self.controller = require("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr").getInstance()
	
end


function FestivalActWriteLettersWriteCell:refreshCell(info , idx)
	self.index  = idx + 1
	self:refresh()
	self.ui.m_lbDesc:setString(getLang(info))
end

function FestivalActWriteLettersWriteCell:onClickSelect()

       if self.controller.curDescIndex == self.index then 
       	   self.controller.curDescIndex  = 0
       	   
       	   
       else
            self.controller.curDescIndex  = self.index
       end

       
       CCSafeNotificationCenter:postNotification("FestivalActWriteLettersWriteCell_touch")
end





function FestivalActWriteLettersWriteCell:refresh()
	-- body
	 self.ui.m_sprSelect:setVisible(self.controller.curDescIndex == self.index)
	
end


function FestivalActWriteLettersWriteCell:onEnter()
     registerScriptObserver(self, self.refresh, "FestivalActWriteLettersWriteCell_touch")
end

function FestivalActWriteLettersWriteCell:onExit()	
	  unregisterScriptObserver(self, "FestivalActWriteLettersWriteCell_touch")


end







return FestivalActWriteLettersWriteCell
