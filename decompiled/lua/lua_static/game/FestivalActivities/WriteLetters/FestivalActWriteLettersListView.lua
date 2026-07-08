local FestivalActWriteLettersListView = class("FestivalActWriteLettersListView", function( )
	  return PopupBaseView:create()
end)

function  FestivalActWriteLettersListView:ctor()

	self.controller = require("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr").getInstance()
end

function FestivalActWriteLettersListView:create()
	local view = FestivalActWriteLettersListView.new()
	
	Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersListView_ui"):create(view, 0)

	if view:initNode() then return view end
end

function FestivalActWriteLettersListView:initNode( )


   --registerTouchHandler(self)
     self.controller:reqListData()
    

	return true
end

function FestivalActWriteLettersListView:refreshUI( ... )
	-- body
	
	 self.ui:setTableViewDataSource("m_TableView", self.controller.letterList )
	 self.ui.m_lbLettersLimit:setString(getLang("681370",self.controller.lettersLimit))
end


function FestivalActWriteLettersListView:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		return true
	end
	return false
end


function FestivalActWriteLettersListView:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function FestivalActWriteLettersListView:onCloseButtonClick( ... )
	      PopupViewController:call("removePopupView", self)
end 

function FestivalActWriteLettersListView:tableCellTouched(tab, cell)
	-- body
	if not cell  then return end
    local idx = cell:getIdx() +1
      
    local view = Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCheck"):create(self.controller.letterList[idx])
    PopupViewController:call("addPopupView", view)

end

function FestivalActWriteLettersListView:onEnter( )
	registerScriptObserver(self, self.refreshUI, "FestivalActWriteLettersListView_refresh")
   
end



function FestivalActWriteLettersListView:onExit( )
	unregisterScriptObserver(self, "FestivalActWriteLettersListView_refresh")
   
end




return FestivalActWriteLettersListView