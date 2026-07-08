local AlchemyHouseUseToolCell = class("AlchemyHouseUseToolCell",function ()
    return CCTableViewCell:new()
end)

function AlchemyHouseUseToolCell:create()
    local cell = AlchemyHouseUseToolCell.new()
    Drequire("game.workShop.AlchemyHouseUseToolCell_ui"):create(cell)
    return cell
end

function AlchemyHouseUseToolCell:refreshCell(info,idx)
    self.tinfo = info.tinfo
    self.id = self.tinfo:getProperty("itemId")
    self.uuid = self.tinfo:getProperty("uuid")
    self.parent = info.parent
    self.currentNum = self.tinfo:call("getCNT")    
    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(self.id), self.ui.m_picNode, CCSizeMake(100, 100))
    self.ui.m_numLabel:setString(self.currentNum)
    self.ui.m_nameLabel:setString(self.tinfo:call("getName"))

    local desc = getLang(self.tinfo:getProperty("des"))
    --创建描述
    local viewSize = self.ui.m_nodeDesc:getContentSize()
    if not self.scrollView then
    	self.scrollView = cc.ScrollView:create()
		self.scrollView:setViewSize(viewSize)
		self.scrollView:setPosition(CCPoint(0,0))
		self.scrollView:setScale(1.0)
		self.scrollView:ignoreAnchorPointForPosition(true)
		self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		self.scrollView:setClippingToBounds(true)
        self.scrollView:setBounceable(true)
		self.ui.m_nodeDesc:addChild(self.scrollView)  

		self.desLabel = cc.Label:createWithSystemFont(desc, "Helvetica", 19, cc.size(viewSize.width,0))
	    self.desLabel:setColor(cc.c3b(218, 198, 136))
	    self.scrollView:addChild(self.desLabel)

    end
    self.desLabel:setString(desc)
 
	self.scrollView:setContentSize(self.desLabel:getContentSize())
	self.scrollView:setContentOffset(cc.p(0, viewSize.height - self.desLabel:getContentSize().height))
    self.ui.m_useBtn:setEnabled(true)
    if self.currentNum > 0 then
        self.ui.m_moreBtn:setVisible(false)
        self.ui.m_useBtn:setVisible(true)
    else
        self.ui.m_moreBtn:setVisible(true)
        self.ui.m_useBtn:setVisible(false)
    end
end

function AlchemyHouseUseToolCell:onClickUseBtn()
    if not self.parent.lock then
        self.parent:upgradeModelQuality(self.uuid,1)
        self.ui.m_useBtn:setEnabled(false)
    end
end

function AlchemyHouseUseToolCell:onClickMoreBtn()    
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(self.id))
end

return AlchemyHouseUseToolCell