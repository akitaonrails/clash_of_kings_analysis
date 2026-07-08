local MagicLuckDrawTipView = class("MagicLuckDrawTipView", PopupBaseView)

function MagicLuckDrawTipView:create(name, callback)
    local view = MagicLuckDrawTipView.new(name, callback)
    Drequire("game.magic.LuckDraw.MagicLuckDrawTipView_ui"):create(view, 1)
    view:initView()
    return view
end

function MagicLuckDrawTipView:ctor(name, callback)
    self.name = name
    self.callback = callback
end

function MagicLuckDrawTipView:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    -- self.ui.m_mainTitle:setString(getLang("176800", self.name))

    local x, y = self.ui.m_mainTitle:getPosition()
    local parent = self.ui.m_mainTitle:getParent()
    local anchor = self.ui.m_mainTitle:getAnchorPoint()
    local dimensions = self.ui.m_mainTitle:getDimensions()

    local info = "<s 20><c 978461ff>" .. getLang("176800", "<c ffffffff> " .. self.name .. "<c 978461ff>") 
    local richText = IFHyperlinkText:call("create", info, dimensions, true, false)
    richText:setAnchorPoint(anchor)
    richText:setPosition(x, y)
    richText:ignoreAnchorPointForPosition(false)
    parent:addChild(richText)

    self.ui.m_tipTitle:setString(getLang("169809"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("confirm"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn, getLang("cancel_btn_label"))
    self.ui.m_selectSp:setVisible(false)
end

function MagicLuckDrawTipView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function MagicLuckDrawTipView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

function MagicLuckDrawTipView:onClickConfirm()
    if self.callback then self.callback() end
    self:closeSelf()
end

function MagicLuckDrawTipView:onClickCancel()
    self:call("closeSelf")
end

function MagicLuckDrawTipView:onClickSet()
    local visible = not self.ui.m_selectSp:isVisible()
    self.ui.m_selectSp:setVisible(visible)

    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    if visible then
        local tomorrowTime = GlobalDataCtr.getTomorrowTime()
        CCUserDefault:sharedUserDefault():setIntegerForKey("MagicLuckDrawTip" .. uid, tomorrowTime)
        CCUserDefault:sharedUserDefault():flush()
    else
        CCUserDefault:sharedUserDefault():setIntegerForKey("MagicLuckDrawTip" .. uid, 0)
        CCUserDefault:sharedUserDefault():flush()
    end
end

return MagicLuckDrawTipView