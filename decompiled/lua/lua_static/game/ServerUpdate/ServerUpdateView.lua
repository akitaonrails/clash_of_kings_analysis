local ServerUpdateView = class("ServerUpdateView", PopupBaseView)

function ServerUpdateView:ctor(resp)
    Drequire("game.ServerUpdate.ServerUpdateView_ui"):create(self, 1)
    self.resp = resp
    self:initView()
end

function ServerUpdateView:initView()
    self.ui.m_version:setString(self.resp.title)
    self.ui.m_date:setString(self.resp.date)

    local viewSize = self.ui.m_scrollNode:getContentSize()
    local scrollView = cc.ScrollView:create(viewSize)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_scrollNode:addChild(scrollView) 

    -- local richText = IFHyperlinkText:call("create", self.resp.content, cc.size(viewSize.width, 40), true, false)
    -- richText:setAnchorPoint(ccp(0, 0))
	-- richText:ignoreAnchorPointForPosition(false)
	-- richText:setTag(6868)
	-- scrollView:addChild(richText)

    self.resp.content = string.gsub(self.resp.content, "\\n", "\n")

    local text = cc.Label:createWithSystemFont(self.resp.content, "Helvetica", 20, cc.size(viewSize.width, 0))
    text:setAnchorPoint(ccp(0, 0))
    text:setColor(cc.c3b(0, 0, 0))
    scrollView:addChild(text)

    local tSize = text:getContentSize()
    -- if tSize.height <= viewSize.height then
    --     scrollView:setTouchEnabled(false)
    -- else
    --     scrollView:setTouchEnabled(true)
    -- end
    scrollView:setContentSize(CCSize(viewSize.width, tSize.height))
    scrollView:setContentOffset(ccp(0, viewSize.height - tSize.height))

    registerTouchHandler(self)
end

function ServerUpdateView:onEnter()

end

function ServerUpdateView:onExit()

end

function ServerUpdateView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function ServerUpdateView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

function ServerUpdateView:onClickClose()
    self:call("closeSelf")
end

return ServerUpdateView