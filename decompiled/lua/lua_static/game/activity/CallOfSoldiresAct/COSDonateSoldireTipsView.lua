local COSDonateSoldireTipsView = class("COSDonateSoldireTipsView", PopupBaseView)

function COSDonateSoldireTipsView:create()
    local view = COSDonateSoldireTipsView.new()
    Drequire("game.activity.CallOfSoldiresAct.COSDonateSoldireTipsView_ui"):create(view, 1)
    view:initView()
    return view
end

function COSDonateSoldireTipsView:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    -- self.ui.m_mainTitle:setString(getLang("176800", name))
    local info = "<s 20><c 978461ff>" .. getLang("182210") 
    self:setTipsLabel(info)
    self.ui.m_tipTitle:setString(getLang("169809"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("confirm"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn, getLang("cancel_btn_label"))
    self.ui.m_selectSp:setVisible(false)
end

function COSDonateSoldireTipsView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function COSDonateSoldireTipsView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

function COSDonateSoldireTipsView:onClickConfirm()
    if self.close then
        self:closeSelf()
        return
    end
    if nil ~= self.tipType and self.tipType == "callback" then
        COSDataController.getInstance():sendCallBackSoldier()
        self.close = true
    else
        CCSafeNotificationCenter:postNotification("msg_battleview_march",CCString:create("yes")) 
        self:closeSelf()
    end
end

function COSDonateSoldireTipsView:onClickCancel()
    self:call("closeSelf")
end

function COSDonateSoldireTipsView:onClickSet()
    local visible = not self.ui.m_selectSp:isVisible()
    self.ui.m_selectSp:setVisible(visible)

    local uid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    if visible then
        local tomorrowTime = GlobalDataCtr.getTomorrowTime()
        CCUserDefault:sharedUserDefault():setIntegerForKey("COSDonateSoldireTipsView" .. uid, tomorrowTime)
        CCUserDefault:sharedUserDefault():flush()
    else
        CCUserDefault:sharedUserDefault():setIntegerForKey("COSDonateSoldireTipsView" .. uid, 0)
        CCUserDefault:sharedUserDefault():flush()
    end
end

function COSDonateSoldireTipsView:create2()
    local view = COSDonateSoldireTipsView.new()
    Drequire("game.activity.CallOfSoldiresAct.COSDonateSoldireTipsView_ui"):create(view, 1)
    view:initView2()
    return view
end

function COSDonateSoldireTipsView:initView2()
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.tipType = "callback"
    local info = "<s 20><c 978461ff>" .. getLang("182214")
    self:setTipsLabel(info)

    self.ui.m_tipTitle:setString(getLang("169809"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_confirmBtn, getLang("confirm"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_cancelBtn, getLang("cancel_btn_label"))
    self.ui.m_setBtn:getParent():setVisible(false)
end

function COSDonateSoldireTipsView:setTipsLabel(txt)
    local x, y = self.ui.m_mainTitle:getPosition()
    local parent = self.ui.m_mainTitle:getParent()
    parent:removeChildByTag(20)
    local anchor = self.ui.m_mainTitle:getAnchorPoint()
    local dimensions = self.ui.m_mainTitle:getDimensions()
    local richText = IFHyperlinkText:call("create", txt, dimensions, true, false)
    richText:setAnchorPoint(anchor)
    richText:setPosition(x, y)
    richText:ignoreAnchorPointForPosition(false)
    richText:setTag(20)
    parent:addChild(richText)
end

function COSDonateSoldireTipsView:refreshView2(ref)
    if ref then        
        local num = ref:getCString()
        local txt = "<s 20><c 978461ff>" .. getLang("182215",num)
        self:setTipsLabel(txt)
        self.ui.m_cancelBtn:setVisible(false)
        self.ui.m_confirmBtn:setPositionX(0)
    end
end

function COSDonateSoldireTipsView:onEnter()
    registerScriptObserver(self,self.refreshView2,"msg.COSDonateSoldier.callback")
    registerScriptObserver(self,self.onClickCancel,"msg.COSDonateSoldier.close")
    
end

function COSDonateSoldireTipsView:onExit()
    unregisterScriptObserver(self,"msg.COSDonateSoldier.callback")
    unregisterScriptObserver(self,"msg.COSDonateSoldier.close")
end

return COSDonateSoldireTipsView
