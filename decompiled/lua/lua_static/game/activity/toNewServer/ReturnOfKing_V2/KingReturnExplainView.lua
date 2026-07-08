local KingReturnExplainView = class("KingReturnExplainView",
	function ( )
		return PopupBaseView:create()
	end)

KingReturnExplainView.__index = KingReturnExplainView

function KingReturnExplainView:create(type)
	local view = KingReturnExplainView.new()
	Drequire("game.activity.toNewServer.ReturnOfKing_V2.KingReturnExplainView_ui"):create(view)
	if view:initView(type) then
		return view
	end
end

--type:1 留在本服  2:去往新服，已绑定平台   3:去新服，未绑定
function KingReturnExplainView:initView(type)
	self.ui.m_Title:setString(getLang('108730'))
	-- self.ui.m_labelDesc:setString(getLang('176187'))
	if type == nil then type = 1 end
	local tempText = getLang('176187')
	self.ui.m_btnBind:setVisible(false)
	if type == 3 then
		self.ui.m_btnBind:setVisible(true)		
		self.ui.m_btnLabel:setString(getLang("105258")) --前去绑定
	end


	local viewSize = self.ui.m_nodeDesc:getContentSize()
	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeDesc:addChild(scrollView)
  
    -- self.ui.m_labelDesc:removeFromParent()
	
	-- dump(tempText,"hxq tempText is")
	-- tempText = "<c ffffffff>去新服以<c ff2323ff>1级城堡<c ecdcaaff>重新开拓，您将免费获取总价值<c ffff00ff>3000美元<c ffffffff>的礼包，以及历史充值50%金币、领主经验、VIP点数的返还"
	local contentLabel = IFHyperlinkText:call("create",tempText,cc.size(viewSize.width,0), false, false)
    contentLabel:setAnchorPoint(cc.p(0,0))
    scrollView:addChild(contentLabel)

	local labelSize = contentLabel:getContentSize()
	local contentSize = self.ui.m_nodeDesc:getContentSize()
    scrollView:setContentSize(cc.size(contentSize.width, labelSize.height))
    local viewSize = scrollView:getViewSize()
    if labelSize.height < contentSize.height then
        scrollView:setTouchEnabled(false)
    else
        scrollView:setTouchEnabled(true)
    end
    scrollView:setContentOffset(CCPoint(0, viewSize.height - labelSize.height))

	return true
end

function KingReturnExplainView:onClickBtn( )
	-- self:call("closeSelf")
	PopupViewController:call("removeAllPopupView")
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("OpenSetAccountView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

function KingReturnExplainView:onClickBack( )
	self:call("closeSelf")
end

return KingReturnExplainView