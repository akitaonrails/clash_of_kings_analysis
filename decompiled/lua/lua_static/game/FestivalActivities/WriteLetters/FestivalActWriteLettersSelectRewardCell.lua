local FestivalActWriteLettersSelectRewardCell = class("FestivalActWriteLettersSelectRewardCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function FestivalActWriteLettersSelectRewardCell:create()
	local cell = FestivalActWriteLettersSelectRewardCell.new()
    Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersSelectRewardCell_ui"):create(cell)
    return cell	
end
	
function FestivalActWriteLettersSelectRewardCell:ctor()
	 self.controller = require("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr").getInstance()
	
end


function FestivalActWriteLettersSelectRewardCell:refreshCell(info , idx)
	self.index = idx + 1
	self:refresh()	
	
	 self.ui:setTableViewDataSource("m_listTableView", info.items)
end

function FestivalActWriteLettersSelectRewardCell:onClickSelect()
       if self.controller.curRewardIndex == self.index then return end
       self.controller.curRewardIndex = self.index 
       
        CCSafeNotificationCenter:postNotification("FestivalActWriteLettersSelectRewardCell_touch")
end





function FestivalActWriteLettersSelectRewardCell:refresh()
	-- body
	self.ui.m_sprSelect:setVisible( self.controller.curRewardIndex == self.index )
end


function FestivalActWriteLettersSelectRewardCell:onEnter()
     registerScriptObserver(self, self.refresh, "FestivalActWriteLettersSelectRewardCell_touch")
end

function FestivalActWriteLettersSelectRewardCell:onExit()	
	
    unregisterScriptObserver(self, "FestivalActWriteLettersSelectRewardCell_touch")

end







return FestivalActWriteLettersSelectRewardCell
