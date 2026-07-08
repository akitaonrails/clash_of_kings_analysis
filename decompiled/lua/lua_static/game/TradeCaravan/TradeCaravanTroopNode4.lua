local superClass = Drequire("game.TradeCaravan.TradeCaravanTroopNode3")

local TradeCaravanTroopNode4 = class("TradeCaravanTroopNode3", superClass)

function TradeCaravanTroopNode4:create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
	local view = TradeCaravanTroopNode4.new()
    Drequire("game.TradeCaravan.TradeCaravanTroopNode4_ui"):create(view)
    view:initView(data)
	return view
end

function TradeCaravanTroopNode4:initView(data)   
    self:refreshTroopUIOther(data)
    self:addRewardNode(data)
end

function TradeCaravanTroopNode4:addRewardNode(data)
    self.ui.m_nodeReward:setVisible(true)
    local rewardNode = Drequire("game.TradeCaravan.TradeCaravanTroopRewardNode"):create()
    self.ui.m_nodeReward:addChild(rewardNode)
    self.ui.m_nodeReward:setContentSize(self.ui.m_nodeReward:getContentSize())
    rewardNode:setNodeContentSize(self.ui.m_nodeReward:getContentSize(), false)
    self.m_rewardNode = rewardNode
    self.m_rewardNode:setRewardData(data)
end

function TradeCaravanTroopNode4:refreshRewardData(data)
    self.m_rewardNode:setRewardData(data)
end

return TradeCaravanTroopNode4