local SimpleChatLayer = class("SimpleChatLayer", cc.Layer)

local ENUM_MSG_TYPE =
{
    DIALOG = 1,
    EMOJI = 2,
}

function SimpleChatLayer:ctor(msgMap, msgList, playerMap, rule)
    CCBLoadFile('SimpleChatLayer', self)
    self.msgMap = msgMap
    self.msgList = msgList
    self.playerMap = playerMap

    self.mgr = rule.mgr
    self.chatCd = rule.chatCd
    self.showCd = rule.showCd
    self.notifyKey = rule.notifyKey
    
    self.chatLastTime = 0
    self:initMsgList()
    registerNodeEventHandler(self)
end

function SimpleChatLayer:initMsgList()
    local now = getTimeStamp()
    local showData = {}
    
    for _, data in ipairs(self.msgList) do
        local player = self.playerMap[data.uid]
        if player and now - atoi(data.time) <= self.showCd then
            data.name = player.name
            table.insert(showData, data)
        end
    end

    self.outNode = cc.Node:create()
    self.chatNode = cc.Node:create()
    self.outNode:addChild(self.chatNode)

    local viewSize = self.m_contentNode:getContentSize()
    viewSize.height = viewSize.height - 28

    self.scrollView = cc.ScrollView:create()
    self.scrollView:setViewSize(viewSize)
    self.scrollView:setPosition(ccp(0, 0))
    self.scrollView:ignoreAnchorPointForPosition(true)
    self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.scrollView:setBounceable(true)
    self.scrollView:setPositionY(14)
    self.m_contentNode:addChild(self.scrollView)

    local height = 0
    local msgNum = #showData
    for index = msgNum, 1, -1 do
        local data = showData[index]
        local msgInfo = self.msgMap[data.msgId]
        if msgInfo and atoi(msgInfo.type) == ENUM_MSG_TYPE.DIALOG then
            local dialog = msgInfo.content
            local text = cc.Label:createWithSystemFont(getLang("175220", data.name, getLang(dialog)), "Helvetica", 18, cc.size(340, 0))
            text:setPosition(10, height)
            text:setAnchorPoint(ccp(0, 0))
            text:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
            text:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_BOTTOM)
            text:setColor(cc.c3b(236, 220, 170))
            self.chatNode:addChild(text)

            height = height + text:getContentSize().height + 5
        end
    end
    self.scrollView:setContainer(self.outNode)
    self.scrollView:setContentSize(CCSize(viewSize.width, height))
    self.outNode:setContentSize(CCSize(viewSize.width, height))
    self:updateOffset()
    self.m_redPointSp:setVisible(msgNum > 0)

    CCCommonUtilsForLua:setButtonTitle(self.m_commonSayBtn, getLang("52145753"))
end

function SimpleChatLayer:updateOffset()
    local viewSize = self.scrollView:getViewSize()
    local contentSize = self.outNode:getContentSize()

    if viewSize.height < contentSize.height then
        self.scrollView:setContentOffset(ccp(0, 0))
    else
        self.scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height))
    end
end

function SimpleChatLayer:filterHandler(param)
    self.scrollView:setTouchEnabled(true)

    local now = getTimeStamp()
    if now < self.chatLastTime + self.chatCd then
        LuaController:flyHint("", "", getLang("52145764"))
        return
    end

    local data = dictToLuaTable(param)
    self.mgr:sendChat(data.msgId)
    self.chatLastTime = now
end

function SimpleChatLayer:filterClose()
    self.scrollView:setTouchEnabled(true)
end

function SimpleChatLayer:insertChat(data)
    local msgInfo = self.msgMap[data.msgId]
    if not msgInfo then return end

    if atoi(msgInfo.type) == ENUM_MSG_TYPE.DIALOG then
        local dialog = msgInfo.content
        local text = cc.Label:createWithSystemFont(getLang("175220", data.name, getLang(dialog)), "Helvetica", 18, cc.size(340, 0))
        text:setAnchorPoint(ccp(0, 0))
        text:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        text:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_BOTTOM)
        text:setColor(cc.c3b(236, 220, 170))
        self:adjustChatNode(text)
        self.scrollView:updateInset()
        self:updateOffset()
    end

    if self.m_modelBtn:isEnabled() == false then
        self.m_redPointSp:setVisible(true)
    end
end

local FlyThunderGodMark = 0
function SimpleChatLayer:adjustChatNode(component)
    local height = component:getContentSize().height + 5
    FlyThunderGodMark = FlyThunderGodMark - height
    component:setPosition(10, FlyThunderGodMark)
    self.chatNode:addChild(component)
    self.chatNode:setPositionY(math.abs(FlyThunderGodMark))

    local size = self.outNode:getContentSize()
    self.outNode:setContentSize(cc.size(size.width, size.height + height))
end

function SimpleChatLayer:newMessage(param)
    local data = dictToLuaTable(param)

    if data.chatUid and self.playerMap[data.chatUid] then
        local player = self.playerMap[data.chatUid]
        local msg = {["name"] = player.name, ["msgId"] = data.msgId}
        self:insertChat(msg)
    end
end

function SimpleChatLayer:onEnter()
    registerScriptObserver(self, self.newMessage, self.notifyKey)
    registerScriptObserver(self, self.filterHandler, "msg.simple.commonSay")
    registerScriptObserver(self, self.filterClose, "msg.filter.close")
end

function SimpleChatLayer:onExit()
    unregisterScriptObserver(self, self.notifyKey)
    unregisterScriptObserver(self, "msg.simple.commonSay")
    unregisterScriptObserver(self, "msg.filter.close")
end

function SimpleChatLayer:onClickChatBtn()
    local originScaleY = self.m_chatNode:getScaleY()
    local dst = originScaleY > 0 and 0 or 1
    local scale = cc.ScaleTo:create(0.18, 1.0, dst)
    self.m_chatNode:stopAllActions()
    self.m_chatNode:runAction(scale)
    self.m_modelBtn:setEnabled(dst > 0)
    self.m_redPointSp:setVisible(false)
end

function SimpleChatLayer:onClickCommonSay()
    local count = self.m_filterNode:getChildrenCount()
    if count > 0 then
        self.m_filterNode:removeAllChildren()
        self.scrollView:setTouchEnabled(true)
    else
        local size = cc.size(280, 278)
        local fData = {}

        for msgId, msg in ipairs4ScatteredT(self.msgMap) do
            table.insert(fData, {
                text = getLang(msg.content),
                msgId = msgId,
                postKey = "msg.simple.commonSay",
            })
        end

        local filter = Drequire("game.components.BaseFilter").new(fData, size, 42)
        filter:setAnchorPoint(ccp(0, 0))
        filter:ignoreAnchorPointForPosition(false)
        self.m_filterNode:addChild(filter)

        self.scrollView:setTouchEnabled(false)
    end
end

return SimpleChatLayer