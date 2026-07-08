local FestivalActRedPacketRankView = class("FestivalActRedPacketRankView", function( )
	  return PopupBaseView:create()
end)

function FestivalActRedPacketRankView:ctor()
   dump("FestivalActRedPacketRankView--ctor---")
   ccb_ui = ccb_ui or default_ccb_ui
    Drequire("game.FestivalActivities.FestivalActRedPacketRankView_ui"):create(self,1)
    
  
	
end

function FestivalActRedPacketRankView:create()
	local view = FestivalActRedPacketRankView.new()	

	if view:initNode() then return view end
end

function FestivalActRedPacketRankView:initNode( )

     dump("FestivalActRedPacketRankView--initNode---")
     local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local selfId = playerInfo:getProperty("uid")

    local viewType = 1
    if self.rankType == "all" then
        viewType = 2
    end
    local params = {
        type = "red_envelope",
        viewType = viewType,
        viewSize = self.ui.m_listNode:getContentSize(),
        pageSize = 100,
        selfId = selfId,
    }
    self.rankListView = Drequire("game.CommonPopup.commonRank.CommonRankView"):create(params)
    self.ui.m_listNode:addChild(self.rankListView)

  
	return true
end


function FestivalActRedPacketRankView:onClickBtnBack()
      PopupViewController:call("removePopupView", self)
end

function FestivalActRedPacketRankView:refreshUI()
	  
	
	
end


function FestivalActRedPacketRankView:onEnter( )
   
end



function FestivalActRedPacketRankView:onExit( )
   
end




return FestivalActRedPacketRankView