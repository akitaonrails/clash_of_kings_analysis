local PropaPopupAvatarView = class("PropaPopupAvatarView", PopupBaseView)

function PropaPopupAvatarView:create(data)
    local view = PropaPopupAvatarView.new(data)
    Drequire("game.PropaPopup.PropaPopupDynamicView_ui"):create(view, 1)
    if view:initView() then return view end
end

function PropaPopupAvatarView:ctor(data)
    self.data = data
end

function PropaPopupAvatarView:initView()
    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.nodeccb:setScale(2.0)
    end

    if self.data.title then
        self.ui.m_titleLabel:setString(getLang(self.data.title))
    end

    if self.data.btnTitle then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang(self.data.btnTitle))
    end

    if self.data.btnTitle and self.data.btnTitle ~= "" then
        self.ui.m_gotoBtn:setVisible(true)
    else
        self.ui.m_gotoBtn:setVisible(false)
    end

    if self.data.pic then
        local paras = splitString(self.data.pic, "|")
        if #paras > 0 then 
            local avatar = Drequire("game.avatar.AvatarFaceShowView").new(paras[1])
            if avatar then
                avatar:setPosition(atoi(paras[2]), atoi(paras[3]))
                avatar:setScale(paras[4] and atoi(paras[4]) or 1)
                self.ui.m_picNode:addChild(avatar)
            end
        end
    end

    if self.data.content then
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

        local msgLabel = cc.Label:createWithSystemFont(getLang(self.data.content), "Helvetica", 20, cc.size(viewSize.width, 0)) 
        msgLabel:setColor(cc.c3b(236, 220, 170))
        msgLabel:setAnchorPoint(cc.p(0, 0))
        msgLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        scrollView:addChild(msgLabel)
        local msgHeight = msgLabel:getContentSize().height
        if msgHeight <= viewSize.height then
            scrollView:setTouchEnabled(false)
        end
        scrollView:setContentSize(CCSize(viewSize.width, msgHeight))
        scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))
    end

    registerTouchHandler(self)
    self:setTouchEnabled(true)

    LogController:postEventLog("PropaShowLog", {id = self.data.id})
    
    return true
end

function PropaPopupAvatarView:onEnter()

end

function PropaPopupAvatarView:onExit()
    self:confirmPopup()
end

function PropaPopupAvatarView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function PropaPopupAvatarView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:onClickClose()
end

function PropaPopupAvatarView:onClickGoto()
    if self.data.goType then
        LogController:postEventLog("PropaJumpLog", {id = self.data.id})
        CCCommonUtilsForLua.jumpToTarget(atoi(self.data.goType), self.data.goParam)
    end
    
    self:call("closeSelf")
end

function PropaPopupAvatarView:onClickClose()
    self:call("closeSelf")
    CCSafeNotificationCenter:postNotification("PropaPopupController:next")
end

function PropaPopupAvatarView:confirmPopup()
    require("game.PropaPopup.PropaPopupController").getInstance():confirmPopup(self.data.id)
    CCSafeNotificationCenter:postNotification("PropaPopupController:close")
end

return PropaPopupAvatarView
