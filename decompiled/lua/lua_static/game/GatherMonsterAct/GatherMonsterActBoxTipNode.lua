local GatherMonsterActBoxTipNode = class("GatherMonsterActBoxTipNode", function()
    return cc.Node:create()
end)

function GatherMonsterActBoxTipNode:create()
    local view = GatherMonsterActBoxTipNode.new()
    Drequire("game.GatherMonsterAct.GatherMonsterActBoxTipNode_ui"):create(view)
    return view
end

function GatherMonsterActBoxTipNode:setData(rewardId)
    self.m_rewardId = rewardId
    self:initScrollView()
end

function GatherMonsterActBoxTipNode:initScrollView()
    local rewards = GlobalData:call("getCachedRewardData", self.m_rewardId)
    local rewardArr = arrayToLuaTable(rewards)
    
    local cellHeight = 110
    if #rewardArr < 4 then
        self.ui.m_touchNode:setContentSize(cc.size(500, #rewardArr * cellHeight + 20))
        self.ui.m_listNode:setContentSize(cc.size(500, #rewardArr * cellHeight))
    end

    if not self.m_scrollView then
        self.m_scrollView = cc.ScrollView:create()
        self.m_listViewSize = self.ui.m_listNode:getContentSize()
        self.m_scrollView:setViewSize(self.m_listViewSize)
        self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_scrollView:ignoreAnchorPointForPosition(true)
        self.m_scrollView:setClippingToBounds(true)
        self.m_scrollView:setBounceable(true)
        self.ui.m_listNode:addChild(self.m_scrollView)
    else
        self.m_scrollView:getContainer():removeAllChildren()
        self.m_listViewSize = self.ui.m_listNode:getContentSize()
        self.m_scrollView:setViewSize(self.m_listViewSize)
    end

    local viewSize = self.ui.m_listNode:getContentSize()

    local height = #rewardArr * cellHeight
    local viewSize = self.ui.m_listNode:getContentSize()
    if height < viewSize.height then
        height = viewSize.height
    end

    for i, data in ipairs(rewardArr) do
        local cell = Drequire("game.GatherMonsterAct.GatherMonsterActBoxTipNodeCell"):create()
        cell:setData(data)
        cell:setPosition(cc.p(0, height - (i - 1) * 110 - 110))
        self.m_scrollView:addChild(cell)
    end

    self.m_scrollView:setContentSize(cc.size(viewSize.width, height))
    self.m_scrollView:setTouchEnabled(height > viewSize.height)
    self.m_scrollView:setContentOffset(cc.p(0, viewSize.height - height))
end


function GatherMonsterActBoxTipNode:getArrow()
    return self.ui.m_arrow
end

function GatherMonsterActBoxTipNode:getTouchNode()
    return self.ui.m_touchNode
end


return GatherMonsterActBoxTipNode