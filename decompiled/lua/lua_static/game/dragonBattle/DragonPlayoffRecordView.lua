
local DragonPlayoffRecordView = class("DragonPlayoffRecordView",
    function()
        return PopupBaseView:create()
    end
)
DragonPlayoffRecordView.__index = DragonPlayoffRecordView

function DragonPlayoffRecordView:create()
    dump("DragonPlayoffRecordView:create+++")
    local view = DragonPlayoffRecordView.new()
    Drequire("game.dragonBattle.DragonPlayoffRecordView_ui"):create(view)
    if view:initView() then
        return view
    end
    return ret
end

function DragonPlayoffRecordView:initView()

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
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_confirmBtn, getLang("101274"))
    self:setCmdGetData()
    
    return true
end

function DragonPlayoffRecordView:setCmdGetData()
    local cmd = Drequire("game.command.DragonPlayoffRecordCmd"):create()
    cmd:send()
end

function DragonPlayoffRecordView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function DragonPlayoffRecordView:onClickConfirm()
    PopupViewController:call("removePopupView", self)
end

function DragonPlayoffRecordView:refreshView(dict)
    if dict then
        self.params = dictToLuaTable(dict)
        -- dump(self.params,"DragonPlayoffRecordView:initView+++", 10)
        local title1 = getLang("9710611")
        local info1 = getLang("9710612") .. "  " .. tostring(self.params.total_join) .. "/" .. tostring(self.params.need_join) .. "\n"
        info1 = info1 .. getLang("9710613") .. "   " .. tostring(self.params.total_minute) .. "/" .. tostring(self.params.need_minute) .. "\n"
        info1 = info1 .. getLang("9710614") .. "  " .. tostring(self.params.total_score) .. "/" .. tostring(self.params.need_score) .. "\n"
        if self.params.is_in_topper == "0" then
            info1 = info1 .. getLang("9710615") .. "   0/1\n\n"
        else
            info1 = info1 .. getLang("9710615") .. "   1/1\n\n"
        end
        info1 = info1 .. getLang("9710616") .. "\n"
        local title2 = getLang("9710617")
        local info2 = getLang("9711012")

        self.ui.m_titleLabel:setString("")
        self:createTitleAndContent(title1, self.ui.m_title1, info1, self.ui.m_nodeContent1)
        self:createTitleAndContent(title2, self.ui.m_title2, info2, self.ui.m_nodeContent2)
    end
end

function DragonPlayoffRecordView:createTitleAndContent(title, nodeTitle, info, nodeInfo)
    nodeTitle:setString(title)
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

function DragonPlayoffRecordView:onEnter()
    local function callback1(pObj) self:refreshView(pObj) end
	local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "DragonPlayoffRewcordView:refreshView")
end

function DragonPlayoffRecordView:onExit()
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "DragonPlayoffRewcordView:refreshView")
end

function DragonPlayoffRecordView:onTouchBegan(x, y)
    -- dump("DragonPlayoffRecordView:onTouchBegan+++")
    self.touchedInView = true
    return true
end

function DragonPlayoffRecordView:onTouchMoved(x, y)
    self.touchedInView = false
end

function DragonPlayoffRecordView:onTouchEnded(x, y)
    -- dump("DragonPlayoffRecordView:onTouchEnded+++")
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        self:onCloseButtonClick()
    end
end

return DragonPlayoffRecordView

