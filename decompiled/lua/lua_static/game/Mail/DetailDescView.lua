local DetailDescView = class("DetailDescView", PopupBaseView)

function DetailDescView:create(configType)
    local view = DetailDescView.new(configType)
    Drequire("game.Mail.DetailDescView_ui"):create(view, 1)
    view:initView()
    return view
end

function DetailDescView:ctor(configType)
    self.configType = configType
    self.configDesData = require("game.Mail.MailConfigManager").getManager():getConfigDesData(configType)
end

function DetailDescView:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.nodeccb:setScale(2.0)
    end
    self:showDescNode()
end

function DetailDescView:showDescNode()
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_nodeDesc:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_nodeDesc:addChild(scrollView)

    local height = 0
    local contentNode = cc.Node:create()

    for index = #self.configDesData, 1, -1 do
        local data = self.configDesData[index]
        local iconSp = CCLoadSprite:createSprite(data.icon .. ".png", CCLoadSpriteType.CCLoadSpriteType_GOODS)
        CCCommonUtilsForLua:setSpriteMaxSize(iconSp, 48)
        iconSp:setPosition(24, height + 30)
        contentNode:addChild(iconSp)

        local numTxt = cc.Label:createWithSystemFont(getLang(data.desc), "Helvetica", 22, cc.size(428, 0))
        numTxt:setPosition(72, height + 41)
        numTxt:setAnchorPoint(ccp(0, 1))
        numTxt:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        numTxt:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
        numTxt:setColor(cc.c3b(84, 55, 0))
        contentNode:addChild(numTxt)

        height = height + 66
    end
    scrollView:addChild(contentNode)
    if height <= viewSize.height then scrollView:setTouchEnabled(false) end
    scrollView:setContentSize(CCSize(viewSize.width, height))
    scrollView:setContentOffset(ccp(0, viewSize.height - height))
end

function DetailDescView:onEnter()

end

function DetailDescView:onExit()

end

function DetailDescView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function DetailDescView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    self:call("closeSelf")
end

function DetailDescView:onClickClose()
    self:call("closeSelf")
end

return DetailDescView