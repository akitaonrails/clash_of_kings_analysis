local FestivalActWriteLettersSelectReward = class("FestivalActWriteLettersSelectReward", function( )
	  return PopupBaseView:create()
end)

function  FestivalActWriteLettersSelectReward:ctor()

    
	self.controller = require("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr").getInstance()
end

function FestivalActWriteLettersSelectReward:create()
	local view = FestivalActWriteLettersSelectReward.new()	
	Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersSelectReward_ui"):create(view, 0)

	if view:initNode() then return view end
end

function FestivalActWriteLettersSelectReward:initNode( )


     registerTouchHandler(self)
     self.ui:setTableViewDataSource("m_listTableView", self.controller.rewards )

	return true
end



function FestivalActWriteLettersSelectReward:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		return true
	end
	return false
end


function FestivalActWriteLettersSelectReward:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function FestivalActWriteLettersSelectReward:onClickSave( ... )
	      PopupViewController:call("removePopupView", self)
	       CCSafeNotificationCenter:postNotification("FestivalActWriteLettersWriteView_refresh")
	      
end 

function FestivalActWriteLettersSelectReward:onEnter( )
   
end



function FestivalActWriteLettersSelectReward:onExit( )
   
end




return FestivalActWriteLettersSelectReward