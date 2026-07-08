local ServerUpdateTimeView = class("ServerUpdateTimeView", PopupBaseView)

function ServerUpdateTimeView:ctor(resp)
    Drequire("game.ServerUpdate.ServerUpdateView_ui"):create(self, 1)
    self.resp = resp
    self:initView()
end

function ServerUpdateTimeView:initView()
    self.ui.m_version:setString(self.resp.title)
    self.ui.m_date:setString(self.resp.date)

    local viewSize = self.ui.m_scrollNode:getContentSize()
    local scrollView = cc.ScrollView:create(viewSize)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_scrollNode:addChild(scrollView) 


    self.resp.content = string.gsub(self.resp.content, "\\n", "\n")

    local text = cc.Label:createWithSystemFont(self.resp.content, "Helvetica", 20, cc.size(viewSize.width, 0))
    text:setAnchorPoint(ccp(0, 0))
    text:setColor(cc.c3b(0, 0, 0))
    scrollView:addChild(text)

    local tSize = text:getContentSize()
    scrollView:setContentSize(CCSize(viewSize.width, tSize.height))
    scrollView:setContentOffset(ccp(0, viewSize.height - tSize.height))

    registerTouchHandler(self)
end

function ServerUpdateTimeView:onEnter()

end

function ServerUpdateTimeView:onExit()

end

function ServerUpdateTimeView:onTouchBegan(x, y)
    if not isTouchInsideVis(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function ServerUpdateTimeView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

function ServerUpdateTimeView:onClickClose()
    self:call("closeSelf")
end

return ServerUpdateTimeView