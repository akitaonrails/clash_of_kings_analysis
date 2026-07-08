local FestivalActWriteLettersCheck = class("FestivalActWriteLettersCheck", function( )
	  return PopupBaseView:create()
end)

function  FestivalActWriteLettersCheck:ctor(data)

    
	self.controller = require("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCtr").getInstance()
	self.data  = data
end

function FestivalActWriteLettersCheck:create(data)
	local view = FestivalActWriteLettersCheck.new(data)
	
	Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersCheck_ui"):create(view, 0)

	if view:initNode() then return view end
end

function FestivalActWriteLettersCheck:initNode( )
     

     registerTouchHandler(self)
     self.ui:setTableViewDataSource("m_listTableView", self.data.rewardData )

     self.ui.m_getBtn:setEnabled(self.data.status == 0)
      --创建 规则说明
      local text = self.data.status == 0  and "681373" or "681374"

      CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang(text))   

	 scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_nodeDesc:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView:setClippingToBounds(true)
	scrollView:setBounceable(true)
	self.ui.m_nodeDesc:addChild(scrollView)  

	self.desLabel = cc.Label:createWithSystemFont(self.data.contents, "Helvetica", 20, cc.size(viewSize.width,0))
	self.desLabel:setColor(cc.c3b(05, 02, 00))
	scrollView:addChild(self.desLabel)

	scrollView:setContentSize(self.desLabel:getContentSize())
	scrollView:setContentOffset(cc.p(0, viewSize.height - self.desLabel:getContentSize().height))

	return true
end




function FestivalActWriteLettersCheck:onTouchBegan( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		return true
	end
	return false
end


function FestivalActWriteLettersCheck:onTouchEnded( x,y )
	if not touchInside(self.ui.m_nodeLayer, x, y) then
		  PopupViewController:call("removePopupView", self)
	end
end

function FestivalActWriteLettersCheck:onClickGet( ... )
	     
	      self.ui.m_getBtn:setEnabled(false)
	      self.controller:reqListGetRewad(self.data.letterId)
end 
function FestivalActWriteLettersCheck:onCloseButtonClick( ... )
	-- body
	PopupViewController:call("removePopupView", self)
end

function FestivalActWriteLettersCheck:onEnter( )
   
end



function FestivalActWriteLettersCheck:onExit( )
   
end




return FestivalActWriteLettersCheck