local LuaFlyHintGuideView = class("LuaFlyHintGuideView", PopupBaseView)

function LuaFlyHintGuideView:create()
    local view = LuaFlyHintGuideView.new()
    Drequire("game.flyHint.FlyHintUI.LuaFlyHintGuideView_ui"):create(view, 1)
    view:initView()
    return view
end

function LuaFlyHintGuideView:ctor()

end

function LuaFlyHintGuideView:initView()
    self:setHDPanelFlag(true)

    registerTouchHandler(self)
    self:setTouchEnabled(true)
    
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.nodeccb:setScale(2.0)
    end

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("confirm"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("168523"))

    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_dialogNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_dialogNode:addChild(scrollView)

    local msgLabel = cc.Label:createWithSystemFont(getLang("560012"), "Helvetica", 18, cc.size(viewSize.width,0)) 
    msgLabel:setColor(cc.c3b(255, 255, 255))
    msgLabel:setAnchorPoint(cc.p(0, 0))
    scrollView:addChild(msgLabel)
    local msgHeight = msgLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight))
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))
end

function LuaFlyHintGuideView:onEnter()

end

function LuaFlyHintGuideView:onExit()

end

function LuaFlyHintGuideView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function LuaFlyHintGuideView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

function LuaFlyHintGuideView:onClickConfirm()
    self:call("closeSelf")
end

function LuaFlyHintGuideView:onClickGoTo()
    self:call("closeSelf")
	local view = Drequire("game.setting.InnerSettingView"):create(27)
	PopupViewController:addPopupInView(view) 
end

return LuaFlyHintGuideView