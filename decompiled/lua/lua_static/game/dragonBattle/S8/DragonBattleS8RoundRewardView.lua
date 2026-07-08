-- 巨龙s8 轮次奖励view
local DragonBattleS8RoundRewardView = class("DragonBattleS8RoundRewardView", PopupBaseView)

function DragonBattleS8RoundRewardView:create()
    local view = DragonBattleS8RoundRewardView.new()
    Drequire("game.dragonBattle.S8.DragonBattleS8RoundRewardView_ui"):create(view, 0)
    view:initView()
    return view
end

function DragonBattleS8RoundRewardView:initView()
    local viewSize = self.ui.m_rewardNode:getContentSize()
    self.ui.m_lblDes:setVisible(true)
    self.ui.m_lblDes:setString(getLang("52139113"))
    self.rankRewardNode = Drequire("game.dragonBattle.S8.S8RoundRewardNode"):create(viewSize)
    self.ui.m_rewardNode:addChild(self.rankRewardNode)
end

function DragonBattleS8RoundRewardView:onEnter()
    UIComponent:call("showPopupView", 1)
end

function DragonBattleS8RoundRewardView:onExit()

end

return DragonBattleS8RoundRewardView