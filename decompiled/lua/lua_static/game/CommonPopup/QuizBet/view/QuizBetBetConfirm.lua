
-- 巨龙竞猜 确认框
local QuizBetBetConfirm = class("QuizBetBetConfirm",
	function()
		return PopupBaseView:create()
	end
)

function QuizBetBetConfirm:create(callback, title, btnTitle1, btnTitle2)
	local view = QuizBetBetConfirm.new()
	Drequire("game.CommonPopup.QuizBet.view.QuizBetBetConfirm_ui"):create(view, 1)
	if view:initView(callback, title, btnTitle1, btnTitle2) then
		return view
	end
end

function QuizBetBetConfirm:initView(callback, title, btnTitle1, btnTitle2)
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	self.callBack = callback
	self.ui.m_titleLabel:setString(title)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCancel, btnTitle1)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnBet, btnTitle2)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	return true
end

function QuizBetBetConfirm:onEnter( )
	
end

function QuizBetBetConfirm:onExit( )
	
end

function QuizBetBetConfirm:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function QuizBetBetConfirm:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function QuizBetBetConfirm:onCloseButtonClick()
	self:call("closeSelf")
end

function QuizBetBetConfirm:onClickBet(pSender, event)
	if self.callBack then
		self.callBack()
	end
	self:call("closeSelf")
end

function QuizBetBetConfirm:onClickCancel(pSender, event)
	self:call("closeSelf")
end

function QuizBetBetConfirm:setRewardIcon(num, iconSpr)
	self.ui.m_titleLabel:setVisible(false)

	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerContent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerContent:addChild(scrollView)

    local ruleContent1 = cc.Label:createWithSystemFont(getLang("52575091"), "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent1:setColor(cc.c3b(223, 41, 44))
    scrollView:addChild(ruleContent1)
	local height1 = ruleContent1:getContentSize().height+40
    
	local numLabel = cc.Label:createWithSystemFont(CC_CMDITOAL(num), "Helvetica", 20, cc.size(0.0,0))
	numLabel:setColor(cc.c3b(61, 200, 255))
	local line = CCLoadSprite:call("createScale9Sprite", "line_white.png")
    line:setPreferredSize(CCSize(numLabel:getContentSize().width+100, 2))
    line:setAnchorPoint(cc.p(0.5, 0.5))
    line:setPosition(cc.p(0, -20))
	line:setColor(cc.c3b(61, 200, 255))
	local nodeExt = cc.Node:create()
	nodeExt:setPosition(cc.p(viewSize.width/2, height1))
	iconSpr:setPosition(ccp(25, 0))
	numLabel:setAnchorPoint(cc.p(1, 0.5))
	nodeExt:addChild(numLabel)
	nodeExt:addChild(iconSpr) 
	nodeExt:addChild(line) 
	scrollView:addChild(nodeExt)
	local height2 = 30

	local ruleContent2 = cc.Label:createWithSystemFont(getLang("52575090"), "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent2:setColor(cc.c3b(223, 41, 44))
	ruleContent2:setPosition(cc.p(0, height1+height2))
    scrollView:addChild(ruleContent2)
	local height3 = ruleContent2:getContentSize().height
    
	scrollView:setContentSize(cc.size(viewSize.width,height1 + height2 + height3))
	scrollView:setContentOffset(cc.p(0, viewSize.height - height1 - height2 - height3))
end

return QuizBetBetConfirm