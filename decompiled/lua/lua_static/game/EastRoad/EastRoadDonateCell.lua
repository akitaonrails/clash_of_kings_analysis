----漫游东大路捐献cell
local EastRoadDonateCell = class("EastRoadDonateCell", function ( ) 
	return CCTableViewCell:new() 
	-- body
end)

function EastRoadDonateCell:create()
	local cell = EastRoadDonateCell.new()
    Drequire("game.EastRoad.EastRoadDonateCell_ui"):create(cell)
    return cell	
end
	
function EastRoadDonateCell:ctor()
    self.ctrl = require("game.EastRoad.EastRoadCtl"):getInstance()
end


function EastRoadDonateCell:refreshCell(info , idx)

    self.info = info
	local desc = ""
	if info.itemId == 0 then
		desc = getLang(info.desc)
		self.ui.m_nameLabel:setString(getLang(info.name))
	    self.ui.m_useBtn:setVisible(false)
		self.ui.m_moreBtn:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_moreBtn, getLang("52045286"))
	else
		local name = CCCommonUtilsForLua:call("getNameById", tostring(info.itemId))
		self.ui.m_nameLabel:setString(name)
		desc = CCCommonUtilsForLua:call("getPropById", tostring(info.itemId), "description")
		
		local  itemData = {}
		itemData.type = 0
		itemData.itemId = info.itemId 
		LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_picNode, 78, nil, nil, nil, true)
		self.ui.m_numLabel:setString(info.num)
		
		self.ui.m_useBtn:setVisible(getToolCount(info.itemId) > info.num)
		self.ui.m_moreBtn:setVisible(getToolCount(info.itemId) <= info.num)
	end
	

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
	self.scrollView:setTouchEnabled(viewSize.height < self.desLabel:getContentSize().height)
end


function EastRoadDonateCell:onClickUseBtn( ... )
	
  local  data = {}
	data.itemId = self.info.itemId
	data.minNum = 1
	data.maxNum = math.floor(getToolCount(self.info.itemId)/self.info.num)
	data.content = "52045270"
	data.contentNum = self.info.score
	
	data.content1 = "52045269;"..self.info.num
   
	data.btn1Name = getLang("52045268").."x"..data.maxNum
	data.btn2Name = getLang("52045267")
    data.okCallBack = function (num)
	     local curView = PopupViewController:call("getCurrentPopupView")  
         PopupViewController:call("removePopupView", curView)
         self.ctrl:reqDonate( self.info.itemId, num * self.info.num)     
     end

	data.cancelCallBack = function ( ... )		
	    local curView = PopupViewController:call("getCurrentPopupView")  
       PopupViewController:call("removePopupView", curView)
	   self.ctrl:reqDonate( self.info.itemId, data.maxNum * self.info.num)    
	end

	local view = Drequire("game.EastRoad.DonateItemSelectUI"):create(data)
      PopupViewController:addPopupView(view)     
    
end

function EastRoadDonateCell:onClickMoreBtn()
     if  self.info.itemId == 0 then
		local view = Drequire("game.EastRoad.EastRoadCommonDonate"):create()
		PopupViewController:call("addPopupInView", view)
	 else
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.info.itemId))
		PopupViewController:call("addPopupView", view)
	end
end


function EastRoadDonateCell:onEnter()
  
end

function EastRoadDonateCell:onExit()	

end







return EastRoadDonateCell
