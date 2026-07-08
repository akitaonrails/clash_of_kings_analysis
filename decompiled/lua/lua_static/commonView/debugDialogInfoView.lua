local debugDialogInfoView = class("debugDialogInfoView",
    function()
        return PopupBaseView:create()
    end
)
debugDialogInfoView.__index = debugDialogInfoView

function debugDialogInfoView:create(strShow)
    local view = debugDialogInfoView.new()
    Drequire("commonView.debugDialogInfoView_ui"):create(view, 0)
    if view:initView(strShow) then
        return view
    end
end

function debugDialogInfoView:initView(strShow)

    -- self:call("showCloseBtn", true)
    -- 基本信息描述滑动
    self.ui.m_showlabel:setString(strShow)
    local labelSize = self.ui.m_showlabel:getContentSize()
    local winSize = self:getContentSize()
    if labelSize.height > winSize.height - 200 then
        local scrollView = cc.ScrollView:create()
        local viewSize = self.ui.m_infoList:getContentSize()
        scrollView:setViewSize(viewSize)
        scrollView:setPosition(CCPoint(0,0))
        scrollView:setScale(1.0)
        scrollView:ignoreAnchorPointForPosition(true)
        scrollView:setDirection(1)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        -- scrollView:setPosition(cc.p(50, 130))
        self.ui.m_infoList:addChild(scrollView)
        self.m_scrollView = scrollView

        local ruleContent = cc.Label:createWithSystemFont(strShow, "Helvetica", 22, cc.size(0.0,0))
        ruleContent:setColor(cc.c3b(255, 255, 255))
        ruleContent:setAnchorPoint(cc.p(0, 0))
        ruleContent:setDimensions(viewSize.width, 0)
        scrollView:addChild(ruleContent)
        self.m_ruleContent = ruleContent

        local size = ruleContent:getContentSize()
        scrollView:setContentSize(size)
        if size.height < viewSize.height then
            scrollView:setTouchEnabled(false)
        else
            scrollView:setContentOffset(ccp(0, viewSize.height - size.height))
        end
        self.ui.m_showlabel:setVisible(false)
    else
        local height = labelSize.height + 20
        if height < 300 then
            height = 300
        end
        local newSize = cc.size(620, height)
        self.ui.m_bg:setContentSize(newSize)
        self.ui.m_closeButton:setPositionY(winSize.height - (winSize.height /2 - newSize.height/2))
    end



    return true
end

function debugDialogInfoView:onCloseButtonClick()
    self:call("closeSelf")
end
--------------------------------------------- 月卡模块End ---------------------------------------------------------
return debugDialogInfoView



