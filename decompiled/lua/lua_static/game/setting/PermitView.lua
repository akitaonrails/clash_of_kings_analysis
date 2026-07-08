--@author:fubin
--@date:2017.08.23

--pre decl
local CCCommonUtils = CCCommonUtilsForLua
--class
local PermitView = class("PermitView",
    function()
        return PopupBaseView:create()
    end
)

--functions
function PermitView:create()
    local ret = PermitView.new()
    Drequire("game.setting.PermitView_ui"):create(ret, 1)
    if (ret and ret:initView()) then
        --
    else
        ret = nil
    end
    return ret
end

function PermitView:initView()
    --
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
    self.m_scrollView = scrollView

    self.ui.m_titleLabel:setString(_lang("9440223"))
    self.ui.m_desLabel:setString(_lang("9440225"))
    CCCommonUtils:setButtonTitle(self.ui.m_okButton, _lang("9440226"))
    self.ui.m_yesSprite:setVisible(true)

    local msgLabel = cc.Label:createWithSystemFont(_lang("9440224"), "Helvetica", 18, cc.size(0.0,0))  --9440224
    msgLabel:setColor(cc.c3b(255, 255, 255))
    msgLabel:setAnchorPoint(cc.p(0, 0))
    self.m_scrollView:addChild(msgLabel)
    local msgHeight = msgLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight));
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight));

    return true
end

function PermitView:onEnter()
end

function PermitView:onExit()
end

function PermitView:onYesButtonClick(  )
    local bshow = self.ui.m_yesSprite:isVisible()
    self.ui.m_yesSprite:setVisible( not bshow )
    self.ui.m_okButton:setEnabled( not bshow )
end

function PermitView:onCloseButtonClick(  )
    PopupViewController:call("removeLastPopupView")
end

function PermitView:onOkButtonClick()
    PopupViewController:call("removeLastPopupView")
end

return PermitView
