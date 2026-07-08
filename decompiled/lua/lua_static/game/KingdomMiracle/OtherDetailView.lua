local OtherDetailView = class("OtherDetailView", PopupBaseView)

local showLimit = 4

function OtherDetailView:create(worldId)
    local view = OtherDetailView.new(worldId)
    Drequire("game.KingdomMiracle.OtherDetailView_ui"):create(view, 0)
    view:initView()
    return view
end

function OtherDetailView:ctor(worldId)
    self.worldId = worldId
end

function OtherDetailView:initView()
    self:setHDPanelFlag(true)
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self.ui.nodeccb:setScale(2.0)
    end

    self.ui.m_labelTitle:setString(getLang("9200731"))
    self.ui.m_listNode:removeAllChildren()

    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_listNode:addChild(scrollView)

    local msgLabel = cc.Label:createWithSystemFont(getLang("9200733"), "Helvetica", 18, cc.size(viewSize.width, 0)) 
    msgLabel:setColor(cc.c3b(184, 172, 132))
    msgLabel:setAnchorPoint(cc.p(0, 0))
    scrollView:addChild(msgLabel)
    local msgHeight = msgLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight))
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))

    require("game.KingdomMiracle.KingdomMiracleManager").getOtherDetail(self.worldId)

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnOK, getLang("9400630"))

    registerTouchHandler(self)
    self:setTouchEnabled(true)
end

function OtherDetailView:updateView(ref)
    if ref and ref:objectForKey("detail") then
        local sourceData = dictToLuaTable(ref)
        
        local showNum = 0
        for kingdom, value in ipairs4ScatteredT(sourceData.detail or {}) do
            showNum = showNum + 1
            
            if showNum > showLimit then break end
            
            if self.ui["m_labelKingdom" .. showNum] then
                self.ui["m_labelKingdom" .. showNum]:setString("#" .. kingdom)
            end

            if self.ui["m_labelDesc" .. showNum] then
                self.ui["m_labelDesc" .. showNum]:setString(getLang("9200732"))
            end

            if self.ui["m_labelValue" .. showNum] then
                self.ui["m_labelValue" .. showNum]:setString(CC_CMDITOA(value))
            end
        end
    end
end

function OtherDetailView:onEnter()
    local function callback1(ref) self:updateView(ref) end
    local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "OtherDetailView:updateView")
end

function OtherDetailView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "OtherDetailView:updateView")
end

function OtherDetailView:onClickBtnOK()
	PopupViewController:call("removePopupView", self)
end

function OtherDetailView:onTouchBegan(x, y)
	self.touchX = x
	self.touchY = y
	return true
end

function OtherDetailView:onTouchEnded(x, y)
	if not isTouchInside(self.ui.m_bg, self.touchX, self.touchY) then
		self:onClickBtnOK()
	end
end

return OtherDetailView