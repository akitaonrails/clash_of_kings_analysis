
local CommonInfoViewNew = class("CommonInfoViewNew",
    function()
        return PopupBaseView:create()
    end
)
CommonInfoViewNew.__index = CommonInfoViewNew

local function addTestColor(node, color)
    if not color then
     color = 127
    end
    local size = node:getContentSize()
    local layer = cc.LayerColor:create(cc.c4b(color, color, color, 127), size.width, size.height)
    node:addChild(layer, -1)
end

function CommonInfoViewNew:create(params)
    local view = CommonInfoViewNew.new()
    CCLoadSprite:call("doResourceByCommonIndex", 666, true)
    Drequire("game.DressIntroduction.CommonInfoViewNew_ui"):create(view)
    if view:initView(params) then
        return view
    end
    return ret
end

function CommonInfoViewNew:initView(params)
    -- dump(params,"CommonInfoViewNew:initView+++")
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

    local ruleContent = cc.Label:createWithSystemFont(info, "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(147, 147, 147))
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

function CommonInfoViewNew:setCloseCallback(callback)
    -- body
    self.m_callback = callback
end

function CommonInfoViewNew:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function CommonInfoViewNew:onCloseButtonClick()
    self:playClickSound()
    PopupViewController:call("removePopupView", self)
end

function CommonInfoViewNew:onEnter()
    
end

function CommonInfoViewNew:onExit()
   if self.m_callback then
    self.m_callback()
   end
end

function CommonInfoViewNew:onTouchBegan(x, y)
    -- dump("CommonInfoViewNew:onTouchBegan+++")
    self.touchedInView = true
    return true
end

function CommonInfoViewNew:onTouchMoved(x, y)
    self.touchedInView = false
end

function CommonInfoViewNew:onTouchEnded(x, y)
    -- dump("CommonInfoViewNew:onTouchEnded+++")
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        self:onCloseButtonClick()
    end
end

return CommonInfoViewNew

