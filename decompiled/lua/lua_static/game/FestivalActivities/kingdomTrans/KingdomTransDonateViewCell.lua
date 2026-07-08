local KingdomTransDonateViewCell = class("KingdomTransDonateViewCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)





function KingdomTransDonateViewCell:create()
	local cell = KingdomTransDonateViewCell.new()
    Drequire("game.FestivalActivities.kingdomTrans.KingdomTransDonateViewCell_ui"):create(cell)
    return cell	
end
	
function KingdomTransDonateViewCell:ctor()
	self.controller = require("game.FestivalActivities.kingdomTrans.KingdomTransHerosViewController").getInstance()

end


function KingdomTransDonateViewCell:refreshCell(info , idx)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_useBtn, getLang("102137"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_moreBtn, getLang("102162"))
  
    self.info = info
	local name = CCCommonUtilsForLua:call("getNameById", tostring(self.info.itemId))
	self.ui.m_nameLabel:setString(name)
	local desc = CCCommonUtilsForLua:call("getPropById", tostring( self.info.itemId), "description")
	self.ui.m_desLabel:setString(getLang(desc))



    local  itemData = {}
    itemData.type = 0
    itemData.itemId =  self.info.itemId 
	LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_picNode, 78, nil, nil, nil, true)
     
     self.ui.m_numLabel:setString(info.itemNum)


     self.ui.m_useBtn:setVisible(info.itemNum > 0)
     self.ui.m_moreBtn:setVisible(info.itemNum <= 0)

      --创建描述
      local viewSize = self.ui.m_nodeDesc:getContentSize()
    if not  self.scrollView then
    	  self.scrollView = cc.ScrollView:create()
	
		--viewSize = CCSize(viewSize.width, viewSize.height)
		self.scrollView:setViewSize(viewSize)
		self.scrollView:setPosition(CCPoint(0,0))
		self.scrollView:setScale(1.0)
		self.scrollView:ignoreAnchorPointForPosition(true)
		self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.scrollView:setClippingToBounds(true)
		self.scrollView:setBounceable(true)
		self.ui.m_nodeDesc:addChild(self.scrollView)  

		self.desLabel = cc.Label:createWithSystemFont(getLang(desc), "Helvetica", 19, cc.size(viewSize.width,0))
	    self.desLabel:setColor(cc.c3b(218, 198, 136))
	    self.scrollView:addChild(self.desLabel)

    end
    self.desLabel:setString(getLang(desc))
 
	self.scrollView:setContentSize(self.desLabel:getContentSize())
	self.scrollView:setContentOffset(cc.p(0, viewSize.height - self.desLabel:getContentSize().height))
    

	
	   
end


function KingdomTransDonateViewCell:onClickUseBtn( ... )
	
  local  data = {}
	data.itemId = self.info.itemId
	data.minNum = math.min(self.info.itemNum,1)
	data.maxNum = self.info.itemNum	
	data.content = "650262"
	data.contentNum = self.info.donatePoint
	data.btn1Name = getLang("350241")
	data.btn2Name = getLang("115801")
	
	data.okCallBack = function (num)
	     local curView = PopupViewController:call("getCurrentPopupView")  
         PopupViewController:call("removePopupView", curView)
      
         Dprint("reqDonateItem---",self.info.heroId,num,self.info.itemId)
          
         self.controller:reqDonateItem( self.info.heroId,self.info.itemId, num)     

	     
	end

	data.cancelCallBack = function ( ... )		
	    local curView = PopupViewController:call("getCurrentPopupView")  
       PopupViewController:call("removePopupView", curView)
	end

	local view = Drequire("game.FestivalActivities.kingdomTrans.UseItemSelectUI"):create(data)
      PopupViewController:addPopupView(view)     
    
end

function KingdomTransDonateViewCell:onClickMoreBtn()

	 local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.info.itemId))
     PopupViewController:call("addPopupView", view)

end


function KingdomTransDonateViewCell:onEnter()
  
end

function KingdomTransDonateViewCell:onExit()	

end







return KingdomTransDonateViewCell
