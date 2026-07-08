local commonTipsView = class("commonTipsView",
    function ( )
        return PopupBaseView:create()
    end)

commonTipsView.__index = commonTipsView

--说明界面 params = {
--     text, fontSize, color
-- }
function commonTipsView:create(params)
    local view = commonTipsView.new()
    Drequire("game.FestivalActivities.FestivalActivitiesExplainView_ui"):create(view)
    if view:initView(params) then
        return view
    end
end

function commonTipsView:initView(params)
    registerTouchHandler(self)

    self.ui.m_Title:setString(getLang('108730'))    
    local viewSize = self.ui.m_nodeDesc:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeDesc:addChild(scrollView)
    if not params.text or params.text == ""then
        params.text = "Loading..."
    end
    -- local contentLabel = IFHyperlinkparams.Text:call("create",params.text,cc.size(viewSize.width,0), false, false)
    local contentLabel = nil
    if params.beRichText == true then
        contentLabel = IFHyperlinkText:call("create",text,cc.size(viewSize.width,0), false, false)
    else
        contentLabel = cc.Label:create()
        contentLabel:setAnchorPoint(cc.p(0, 0))
        contentLabel:setSystemFontSize(params.fontSize or 20)
        contentLabel:setColor(params.color or cc.c3b(255, 255, 255))
        contentLabel:setString(params.text) --‘永久’
        contentLabel:setPositionY(0)
        contentLabel:setDimensions(viewSize.width, 0)
    end
    contentLabel:setAnchorPoint(cc.p(0,0))
    scrollView:addChild(contentLabel)

    local labelSize = contentLabel:getContentSize()
    local contentSize = self.ui.m_nodeDesc:getContentSize()
    scrollView:setContentSize(cc.size(contentSize.width, labelSize.height))
    local viewSize = scrollView:getViewSize()
    if labelSize.height < contentSize.height then
        scrollView:setTouchEnabled(false)
    else
        scrollView:setTouchEnabled(true)
    end
    scrollView:setContentOffset(CCPoint(0, viewSize.height - labelSize.height))

    return true
end

function commonTipsView:onClickBack( )
    self:call("closeSelf")
end

function commonTipsView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        return true
    end

    return false
end

function commonTipsView:onTouchMoved(x, y)

end

function commonTipsView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        self:call("closeSelf")
    end
end


return commonTipsView