local DragonBattlePlayOffRewardViewNew = class("DragonBattlePlayOffRewardViewNew", PopupBaseView)

function DragonBattlePlayOffRewardViewNew:create()
    local view = DragonBattlePlayOffRewardViewNew.new()
    Drequire("game.dragonBattle.DragonBattlePlayOffRewardViewNew_ui"):create(view, 0)
    view:initView()
    return view
end

function DragonBattlePlayOffRewardViewNew:initView()
    self.ui.m_titleTxt:setString(getLang("9710601"))
    self.ui.m_wlRewardTxt:setString(getLang("9710602"))
    self.ui.m_rankRewardTxt:setString(getLang("9710603"))
    self.ui.m_rankRewardTip:setString(getLang("140781"))
    self:onBtnWlRewardClick()
end

function DragonBattlePlayOffRewardViewNew:onEnter()
    UIComponent:call("showPopupView", 1)
end

function DragonBattlePlayOffRewardViewNew:onExit()

end

function DragonBattlePlayOffRewardViewNew:onBtnWlRewardClick()
    self.ui.m_rewardNode:setVisible(true)
    self.ui.m_rankRewardNode:setVisible(false)

    local x, y = self.ui.m_wlRewardBtn:getPosition()
    self.ui.m_btnSprite:setPosition(x, y)

    if self.wlRewardNode == nil then
        local viewSize = self.ui.m_rewardNode:getContentSize()
        local params = {
            viewSize = viewSize,
            type = 1,
        }
        self.wlRewardNode = Drequire("game.dragonBattle.PlayOffRankRewardNode"):create(params)
        self.ui.m_rewardNode:addChild(self.wlRewardNode)
    end
end

function DragonBattlePlayOffRewardViewNew:onBtnRankRewardClick()
    self.ui.m_rewardNode:setVisible(false)
    self.ui.m_rankRewardNode:setVisible(true)

    local x, y = self.ui.m_rankRewardBtn:getPosition()
    self.ui.m_btnSprite:setPosition(x, y)

    if self.rankRewardNode == nil then
        local viewSize = self.ui.m_rankNode:getContentSize()
        local params = {
            viewSize = viewSize,
            type = 2,
        }
        self.rankRewardNode = Drequire("game.dragonBattle.PlayOffRankRewardNode"):create(params)
        self.ui.m_rankNode:addChild(self.rankRewardNode)
    end
end

return DragonBattlePlayOffRewardViewNew