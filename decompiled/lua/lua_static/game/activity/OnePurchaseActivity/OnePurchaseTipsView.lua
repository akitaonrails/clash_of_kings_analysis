OnePurchaseTipsView = class("OnePurchaseTipsView", function() return PopupBaseView:call("create") end)
OnePurchaseTipsView.__index = OnePurchaseTipsView

function OnePurchaseTipsView:create()
    local ret = OnePurchaseTipsView.new()
    Drequire("game.activity.OnePurchaseActivity.OnePurchaseTipsView_ui"):create(ret, 1)
    if ret:initView() == false then
        return nil
    end
    return ret
end

function OnePurchaseTipsView:initView()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    -- self.ui.m_descLabel:setString(getLang("176010"))
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.node_list:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    -- scrollView:setPosition(cc.p(50, 130))
    self.ui.node_list:addChild(scrollView)
    local ruleContent = cc.Label:createWithSystemFont(getLang("176010"), "Helvetica", 22, cc.size(viewSize.width , 0))
    ruleContent:setColor(cc.c3b(84, 50, 3))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))

    return true;
end

function OnePurchaseTipsView:onEnter()
    UIComponent:call("showPopupView", 1)
end

function OnePurchaseTipsView:onExit()
end

function OnePurchaseTipsView:onCloseButtonClick(  )
    self:call("closeSelf")
end

function OnePurchaseTipsView:onTouchBegan( x, y )
    if not touchInside(self.ui.node_touch, x, y) then
        self:call("closeSelf")
    end
end

return OnePurchaseTipsView