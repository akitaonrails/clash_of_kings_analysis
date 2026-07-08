local PermitDisapprovalViewForEU = class("PermitDisapprovalViewForEU", function()
    return cc.Layer:create()
end
)
PermitDisapprovalViewForEU.__index = PermitDisapprovalViewForEU

------------------------------------------ PermitDisapprovalViewForEU Start --------------------------------------------
function PermitDisapprovalViewForEU.create(type)
    -- dump("PermitDisapprovalViewForEU:create")
    local view = PermitDisapprovalViewForEU.new()
    Drequire("game.setting.PermitDisapprovalViewForEU_ui"):create(view, 0)
    if view:initView(type) == false then
        return nil
    end
    return view
end

function PermitDisapprovalViewForEU:initView(type)
    registerTouchHandler(self)
    self:setTouchEnabled(true)

    self.ui.m_title:setString(getLang("4001012"))
    self.ui.m_plabPrivace:setString(getLang("4001012"))
    self:createScrollView()

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAck, getLang("101274"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCan, getLang("108532"))

    if type == 1 then
        local permitApprove = PlayerInfoController:getPermitApprove() > 0
        if permitApprove then 
            self.ui.m_btnCan:setEnabled(false)
            self.ui.m_btnAck:setEnabled(false)
        else
            self.ui.m_btnCan:setEnabled(true)
            self.ui.m_btnAck:setEnabled(true)
        end
    else
        self.ui.m_btnCan:setEnabled(true)
        self.ui.m_btnAck:setEnabled(true)
    end

    local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE_FOREVIEW)
    layer:addChild(self)
    setLowViewScale(self)
    return true
end

function PermitDisapprovalViewForEU:refreshView(tbl)
    if tbl then
		if tbl.permit > 0 then
            self.ui.m_btnCan:setEnabled(false)
            self.ui.m_btnAck:setEnabled(false)
        else
            self.ui.m_btnCan:setEnabled(true)
            self.ui.m_btnAck:setEnabled(true)
		end
	end
end

function PermitDisapprovalViewForEU:onEnter()
    dump("PermitDisapprovalViewForEU:onEnter")

	local function callback1(pObj) self:refreshView(pObj) end
	local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MsgPermitApproveCommand")

    CCCommonUtilsForLua:call("setHardExitEnabled", false)
end

function PermitDisapprovalViewForEU:onExit()
    dump("PermitDisapprovalViewForEU:onExit")

    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "MsgPermitApproveCommand")

    CCCommonUtilsForLua:call("setHardExitEnabled", true)
end

function PermitDisapprovalViewForEU:onTouchBegan(x, y)
    if touchInside(self.ui.m_plabPrivace, x, y) then
        -- dump("------lijinpeng onTouchBegan web show")
        FaqHelper:call("showSingleFAQ", "45309")
    end
    return true
    
end

function PermitDisapprovalViewForEU:onTouchMoved(x, y)
end

function PermitDisapprovalViewForEU:onTouchEnded(x, y)
end

function PermitDisapprovalViewForEU:createScrollView( )
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_viewContainer:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_viewContainer:addChild(scrollView)

    local msgLabel = cc.Label:createWithSystemFont(getLang("4001020"), "Helvetica", 15, cc.size(viewSize.width,0)) 
    msgLabel:setColor(cc.c3b(255, 255, 255))
    msgLabel:setAnchorPoint(cc.p(0, 0))
    scrollView:addChild(msgLabel)
    local msgHeight = msgLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight));
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight));
end

function PermitDisapprovalViewForEU:onClickCloseBtn( )
 --[[    if self.ui.m_onSpr:isVisible() then
        self:removeFromParent()
    else
        self:onBtnClick()
    end ]]
end

function PermitDisapprovalViewForEU:onClickAck()
    -- dump("------lijinpeng PermitDisapprovalViewForEU:onClickAck")
    PermitCommandController:sendPermit(1)
    self:removeFromParent()
end

function PermitDisapprovalViewForEU:onClickCan()
    Drequire("game.setting.PermitYesNoDialog"):create()
end

return PermitDisapprovalViewForEU

