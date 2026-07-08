--巨龙热身赛奖励展示
local DragonWarmUpRewardView = class("DragonWarmUpRewardView", PopupBaseView)

function DragonWarmUpRewardView:create()
    local view = DragonWarmUpRewardView.new()
    Drequire("game.dragonWarmUpBattle.DragonWarmUpRewardView_ui"):create(view, 0)
    view:initView()
    return view
end

function DragonWarmUpRewardView:initView()
    self.ui.m_titleTxt:setString(getLang("9711048"))
    self.ui.m_rankRewardTip:setString(getLang("9711049"))
    self:addRewardList()
end

function DragonWarmUpRewardView:onEnter()
    UIComponent:call("showPopupView", 1)
end

function DragonWarmUpRewardView:onExit()

end

function DragonWarmUpRewardView:addRewardList()
    self.ui.m_rewardNode:setVisible(true)
    self.ui.m_rankRewardNode:setVisible(false)

    if self.wlRewardNode == nil then
        local viewSize = self.ui.m_rewardNode:getContentSize()
        self.wlRewardNode = Drequire("game.dragonBattle.PersonlyWLRewardNode"):create(viewSize)
        self.ui.m_rewardNode:addChild(self.wlRewardNode)
    end
end

return DragonWarmUpRewardView