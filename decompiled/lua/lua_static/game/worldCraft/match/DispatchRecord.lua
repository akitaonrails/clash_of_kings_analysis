local DispatchRecord = class("DispatchRecord", PopupBaseView)

function DispatchRecord:ctor()
    self.ctrl = require("game.worldCraft.match.MatchController").getInstance()
    Drequire("game.worldCraft.match.RecordView_ui"):create(self, 1)
    self:initNode()
end

function DispatchRecord:initNode()
    registerTouchHandler(self)
    self.ui.m_nameText:setString(getLang("110110"))
    self.ctrl:reqDispatchRecord()
    addLoadingAni(self.ui.m_listNode)
end

function DispatchRecord:refreshNode(param)
    removeLoadingAni(self.ui.m_listNode)

    local data = dictToLuaTable(param)
    if data.list and table.getn(data.list) > 0 then
        self:addRecord(data.list)
    else
        self.ui.m_noDataText:setString(getLang("138130"))
    end
end

function DispatchRecord:addRecord(list)
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(ccp(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_listNode:addChild(scrollView)

    local cNode = cc.Node:create()
    local height = 0
    local count = sizen(list)
    for index = 1, count, 1 do
        local data = list[index]
        local finalStr = getLang("52023002", data.name, getLang(data.pDialogId))
        local record = cc.Label:createWithSystemFont(finalStr, "Helvetica", 22, cc.size(viewSize.width, 0))
        record:setColor(cc.c3b(255, 220, 160))
        record:setPosition(0, height)
        record:setAnchorPoint(cc.p(0, 0))
        record:setDimensions(524, 0)
        record:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        record:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
        
        cNode:addChild(record)

        height = height + record:getContentSize().height
    end

    scrollView:setTouchEnabled(height > viewSize.height)
    scrollView:addChild(cNode)
    scrollView:setContentSize(CCSize(viewSize.width, height))
    scrollView:setContentOffset(ccp(0, viewSize.height - height))
end

function DispatchRecord:onEnter()
    registerScriptObserver(self, self.refreshNode, "msg.craft.dRecord")
end

function DispatchRecord:onExit()
    unregisterScriptObserver(self, "msg.craft.dRecord")
end

function DispatchRecord:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end

    return false
end

function DispatchRecord:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

return DispatchRecord
