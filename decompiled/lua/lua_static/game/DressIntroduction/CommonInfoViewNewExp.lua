
local CommonInfoViewNewExp = class("CommonInfoViewNewExp",
    function()
        return PopupBaseView:create()
    end
)
CommonInfoViewNewExp.__index = CommonInfoViewNewExp

local function addTestColor(node, color)
    if not color then
     color = 127
    end
    local size = node:getContentSize()
    local layer = cc.LayerColor:create(cc.c4b(color, color, color, 127), size.width, size.height)
    node:addChild(layer, -1)
end

function CommonInfoViewNewExp:create(params)
    local view = CommonInfoViewNewExp.new()
    if view:initView(params) then
        return view
    end
end

function CommonInfoViewNewExp:initView(params)
    if self:init(true, 0) == false then
		print("CommonInfoViewNewExp init error")
    	return false
	end
    self:setHDPanelFlag(true)
    local proxy = cc.CCBProxy:create()
    local ccbUri = params.ccbi or "CommonInfoViewNew.ccbi"
    local node = CCBReaderLoad(ccbUri, proxy, self)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    node:registerScriptHandler(onNodeEvent)
    self:addChild(node)
    local winSize = cc.Director:sharedDirector():getIFWinSize()
    self:setContentSize(winSize)

    -- dump(params,"CommonInfoViewNewExp:initView+++")
    local info = params.info
    local title = params.title
    self.m_titleLabel:setString(title)
    local scrollView = cc.ScrollView:create()
    local viewSize = self.m_contentNode1:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.m_contentNode1:addChild(scrollView)
    self.m_scrollView = scrollView

    local fontSize = params.fontSize or 21
    local ruleContent = cc.Label:createWithSystemFont(info, "Helvetica", fontSize, cc.size(viewSize.width,0))
    local txtColor = params.txtColor or cc.c3b(184, 172, 132)
    ruleContent:setColor(txtColor)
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

function CommonInfoViewNewExp:setCloseCallback(callback)
    -- body
    self.m_callback = callback
end

function CommonInfoViewNewExp:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function CommonInfoViewNewExp:onEnter()
    
end

function CommonInfoViewNewExp:onExit()
   if self.m_callback then
    self.m_callback()
   end
end

function CommonInfoViewNewExp:onTouchBegan(x, y)
    -- dump("CommonInfoViewNewExp:onTouchBegan+++")
    self.touchedInView = true
    return true
end

function CommonInfoViewNewExp:onTouchMoved(x, y)
    self.touchedInView = false
end

function CommonInfoViewNewExp:onTouchEnded(x, y)
    -- dump("CommonInfoViewNewExp:onTouchEnded+++")
    if self.touchedInView and not touchInside(self.m_sprBg, x, y) then 
        self:onCloseButtonClick()
    end
end

return CommonInfoViewNewExp

