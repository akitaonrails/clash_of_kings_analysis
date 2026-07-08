local FestivalActCoinFountainReward = class("FestivalActCoinFountainReward", function( )
	  return PopupBaseView:create()
end)





--------奖励界面

function FestivalActCoinFountainReward:ctor(data, ccb_ui)

    self.data = data
	self.controller = require("game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainCtr").getInstance()
end

function FestivalActCoinFountainReward:create(data, ccb_ui)
	local view = FestivalActCoinFountainReward.new(data, ccb_ui)
	ccb_ui = ccb_ui or "game.FestivalActivities.FiveAnniversary.FestivalActCoinFountainReward_ui"
	Drequire(ccb_ui):create(view, 0)
	dump( self.data,"self.data-------")
  
	if view:initNode() then return view end
end

function FestivalActCoinFountainReward:initNode( )

	
   --registerTouchHandler(self)
     CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("101274")) 
     self.ui.m_lbTitleReward:setString(getLang("650319"))    
    
	   self.ui:setTableViewDataSource("m_tableView",  self.data)
	   
	   local ruleStr = ""
	   if #self.controller.clientDialog > 1 then
			local str = self.controller.clientDialog[2]
			local ruleArr = string.split(str, ";")
			ruleStr = getLang(ruleArr[1], ruleArr[2])
	   end

       --描述

    	local scrollView = cc.ScrollView:create()
	
		local viewSize = self.ui.m_nodeDesc:getContentSize()
		scrollView:setViewSize(viewSize)
		scrollView:setPosition(CCPoint(0,0))
		scrollView:setScale(1.0)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		scrollView:setClippingToBounds(true)
		scrollView:setBounceable(true)
		self.ui.m_nodeDesc:addChild(scrollView)  

		local desLabel = cc.Label:createWithSystemFont(ruleStr, "Helvetica", 22, cc.size(viewSize.width,0))
	    desLabel:setColor(cc.c3b(218, 198, 136))
	    scrollView:addChild(desLabel) 
   
 
	    scrollView:setContentSize(desLabel:getContentSize())
	    scrollView:setContentOffset(cc.p(0, viewSize.height - desLabel:getContentSize().height))
    
	
	return true
end





function FestivalActCoinFountainReward:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		return true
	end
	return false
end
function FestivalActCoinFountainReward:onCloseButtonClick( ... )
	 PopupViewController:call("removePopupView", self)
end
function FestivalActCoinFountainReward:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeUI, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end



function FestivalActCoinFountainReward:onEnter( )
   
end
function FestivalActCoinFountainReward:onExit( )
   
end


return FestivalActCoinFountainReward