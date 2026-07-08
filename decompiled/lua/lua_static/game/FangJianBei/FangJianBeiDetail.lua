--class


local FangJianBeiDetail = class("FangJianBeiDetail",
    function()
        return PopupBaseView:create()
    end
)

--functions
function FangJianBeiDetail:create(data, stateChangeCBack)
    local view = FangJianBeiDetail.new()
    Drequire("game.FangJianBei.FangJianBeiDetail_Lua_ui"):create(view, 0)
    view.m_stateChangeCBack = stateChangeCBack
    if view:initView(data) == false then
        return nil
    end

    return view
end


function FangJianBeiDetail:initView(data) --int

    self.m_data = data
    
    self:InitScroll()
    self:InitBtns()
    self:call("setModelLayerDisplay", false)
    self:registerTouchFuncs()

    return true
end

function FangJianBeiDetail:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_pTouchArea, x, y)
        and not isTouchInside(self.ui.m_btn, x, y)
     then
        return true
    end
end

function FangJianBeiDetail:onTouchMoved(x, y)

end

function FangJianBeiDetail:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_pTouchArea, x, y) 
        and not isTouchInside(self.ui.m_btn, x, y)
        then
        -- print("FangJianBeiDetail:onTouchEnded 11111111")
        self:call("closeSelf")
    end
    return true
end

function FangJianBeiDetail:onEnter()
    registerScriptObserver(self, self.onActivityNotify, "miracleBuff.active.result")
    registerScriptObserver(self, self.onCancelNotify, "miracleBuff.cancel.result")
end

function FangJianBeiDetail:onExit()
    unregisterScriptObserver(self, "miracleBuff.active.result")
    unregisterScriptObserver(self, "miracleBuff.cancel.result")
end

function FangJianBeiDetail:InitScroll()
	-- body
    self.ui.m_pNodeScroll:removeAllChildren()
    local scrollSize = self.ui.m_pNodeScroll:getContentSize()
	self.m_scrollView = cc.ScrollView:create(scrollSize)
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL) --kCCScrollViewDirectionVertical

    local bufftextArr = string.split(self.m_data.dialog, "|")
    local buffNumArr = string.split(self.m_data.para, "|")

    local sumH = #bufftextArr * 45
    if sumH < scrollSize.height then
        sumH = scrollSize.height
    end

    for k,v in ipairs(bufftextArr) do
        local text = cc.Label:createWithSystemFont(getLang(v), "Helvetica", 20, cc.size(400,0))
        text:setColor(cc.c3b(200, 200, 80))
        text:setAnchorPoint(cc.p(0, 1))
        text:setPosition(cc.p(10, -45 * k + scrollSize.height))
        self.m_scrollView:addChild(text)

        local numArr =  string.split(buffNumArr[k], ",")
        local effectNum = "0"
        if numArr[2] then
            local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(numArr[1]))
            local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(numArr[1]))
            effectNum = format1 .. numArr[2] .. format2
        end

        -- effectNum = numArr[1]

        local LabelNum = cc.Label:createWithSystemFont(effectNum, "Helvetica", 20, cc.size(0.0,0))
        LabelNum:setColor(cc.c3b(36, 169, 52))
        LabelNum:setAnchorPoint(cc.p(1, 0))
        LabelNum:setPosition( cc.p(scrollSize.width - 80, -45 * k + scrollSize.height ) )
        self.m_scrollView:addChild(LabelNum)
    end

    self.ui.m_pNodeScroll:addChild(self.m_scrollView)
    self.m_scrollView:setContentSize(cc.size(scrollSize.width, sumH))
    self.m_scrollView:setPosition(cc.p(0,0))
    self.m_scrollView:setContentOffset(cc.p(0, scrollSize.height - sumH))
end

function FangJianBeiDetail:InitBtns()
    -- body
    self.ui.m_picNode:removeAllChildren()

    local iconBg = CCLoadSprite:call("createSprite", "color_c_1.png")
    self.ui.m_picNode:addChild(iconBg)
    
    local icon = CCLoadSprite:call("createSprite", self.m_data.icon .. ".png")
    self.ui.m_picNode:addChild(icon)

    self.ui.m_btn:setSwallowsTouches(false)
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btn, getLang("160299"))

    self.ui.m_pYaoQiu:setString(getLang("102130"))

    self.ui.m_pLabelLevel:setString(getLang("160595", self.m_data.level - self.m_data.buildlevel) )
    if self.m_data.isOpen then
        self.ui.m_pLabelLevel:setColor(cc.c3b(0, 255, 0))
    else
        self.ui.m_pLabelLevel:setColor(cc.c3b(255, 0, 0))
    end

    local textId = 160582
    local nOrder = tonumber(self.m_data.order)
    if nOrder >= 1 and nOrder <= 10 then -- 文本中只配了十级光耀
        textId = textId + self.m_data.order
    end 
    self.ui.m_pLabelTitle:setString(getLang( tostring(textId) ))

    self.ui.m_pSpriteBuild:setSpriteFrame(CCLoadSprite:call("loadResource", self.m_data.buildIcon))
    CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_pSpriteBuild,40)

    if not self.m_data.isOpen then
        self.ui.m_btn:setEnabled(false)
    else
        self.ui.m_btn:setEnabled(true)

        if self.m_data.isSelect then
            CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btn, getLang("160326"))
        end
    end

end

function FangJianBeiDetail:onOkBtnClick(pSender, pCCControlEvent)
    if self.m_data.isSelect then 
        local FJBCmd = Drequire("game.FangJianBei.FJBActiveCancelCmd") -- 取消激活
        local cmd = FJBCmd:create(function(isOk) 
                -- self:onActiveCancel(isOk)
            end)
        cmd:sendAndRelease()
    else
        local FJBActiveCmd = Drequire("game.FangJianBei.FJBActiveCmd") -- 激活
        local cmd = FJBActiveCmd:create(self.m_data.order, function(isOk) 
                -- self:onActiveCallBack(isOk)
            end)
        cmd:sendAndRelease()
    end
end


function FangJianBeiDetail:onActiveCallBack(isOk)
    
    if isOk then
        self.m_data.isSelect = true
        if self.m_stateChangeCBack then
            self.m_stateChangeCBack(self.m_data.order, true)
        end
    end
    self:call("closeSelf")
end

function FangJianBeiDetail:onActiveCancel( isOk )
    if isOk then
        self.m_data.isSelect = false
        if self.m_stateChangeCBack then
            self.m_stateChangeCBack(self.m_data.order, false)
        end
    end
    self:call("closeSelf")
end

function FangJianBeiDetail:onActivityNotify(ref)
    local check = ref:getValue()
    self:onActiveCallBack(check)
end

function FangJianBeiDetail:onCancelNotify(ref)
    local check = ref:getValue()
    self:onActiveCancel(check)
end

return FangJianBeiDetail







