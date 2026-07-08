
local NationalWarThroneInfoView = class("NationalWarThroneInfoView",
    function()
        return PopupBaseView:create()
    end
)
NationalWarThroneInfoView.__index = NationalWarThroneInfoView

function NationalWarThroneInfoView:create()
    local view = NationalWarThroneInfoView.new()
    Drequire("game.NationalWar.NationalWarThroneInfoView_ui"):create(view)
    if view:initView(info) then
        return view
    end
    return ret
end

function NationalWarThroneInfoView:initView()
    CCLoadSprite:doResourceByCommonIndex(7, true);
    CCLoadSprite:doResourceByCommonIndex(208, true);
    CCLoadSprite:doResourceByCommonIndex(310, true);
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

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_historyBtn, getLang("110110"))       
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_kingRecordBtn, getLang("110134"))   
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_selectTimeBtn, getLang("110197"))    

    
    return true
end



function NationalWarThroneInfoView:createTitleAndContent(info, nodeInfo)
    local scrollView = cc.ScrollView:create()
    local viewSize = nodeInfo:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    nodeInfo:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(info, "Helvetica", 22, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(184, 172, 132))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
    
end

function NationalWarThroneInfoView:onEnter()
    if self.entery ~= nil then
        self.entery = nil
    end    
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
    end, 1, false))
end

function NationalWarThroneInfoView:onExit()
    if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
    end
end

function NationalWarThroneInfoView:updateTime(dt)
    local now = WorldController:call("getInstance"):call("getTime") / 1000
    if self.startOccupyTime <=0 or self.startOccupyTime > now then
        self.ui.m_progress:setScaleX(0)
        self.ui.m_lblCollectTime:setString(CC_SECTOA(0))
    else
        local timeOccupy = now - self.startOccupyTime
        self.ui.m_progress:setScaleX(math.min(1, timeOccupy / self.m_collectTime))
        self.ui.m_lblCollectTime:setString(CC_SECTOA(timeOccupy))
        if timeOccupy > self.m_collectTime then
            self:onCloseButtonClick()
        end
    end
end

function NationalWarThroneInfoView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function NationalWarThroneInfoView:onTouchMoved(x, y)
    self.touchedInView = false
end

function NationalWarThroneInfoView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_touchNode, x, y) then 
        self:onCloseButtonClick()
    end
end

function NationalWarThroneInfoView:onInfoClick()
    LuaController:call("showFAQ", "45303")
end

return NationalWarThroneInfoView

