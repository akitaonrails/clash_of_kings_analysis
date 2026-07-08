--[[
    HeroStoryView
    英雄故事界面
]]

local HeroStoryView = class("HeroStoryView", PopupBaseView)

function HeroStoryView:create(params)
    local view = HeroStoryView.new()
    Drequire("game.hero.NewUI_v2.HeroStoryView_ui"):create(view)
    if view:initView(params) then
        return view
    end
end

function HeroStoryView:initView(params)
    local info = params.info
    local title = params.title
    self.ui.m_titleLabel:setString(title)
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_contentNode1:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_contentNode1:addChild(scrollView)
    self.m_scrollView = scrollView

    local ruleContent = cc.Label:createWithSystemFont(info, "Helvetica", 20, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(0, 0, 0))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
    self.m_ruleContent = ruleContent

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    return true
end

function HeroStoryView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function HeroStoryView:onEnter()

end

function HeroStoryView:onExit()

end

function HeroStoryView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function HeroStoryView:onTouchMoved(x, y)
    self.touchedInView = false
end

function HeroStoryView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        self:onCloseButtonClick()
    end
end

return HeroStoryView

