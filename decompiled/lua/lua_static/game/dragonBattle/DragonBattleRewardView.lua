local DragonBattleRewardView = class("DragonBattleRewardView", PopupBaseView)

function DragonBattleRewardView:create(params)
    local view = DragonBattleRewardView.new()
    Drequire("game.dragonBattle.DragonBattleRewardView_ui"):create(view, 0)
    view:initView(params)
    return view
end

function DragonBattleRewardView:initView(params)
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    self.k14, self.k15, self.k16 = self.dbs8Ctrl:getS8RewardNumConfig()
    self.ui.m_titleTxt:setString(getLang("140783"))
    self.ui.m_wlRewardTxt:setString(getLang("140779"))
    self.ui.m_rankRewardTxt:setString(getLang("10200491"))
    self.ui.m_rankRewardTip:setString(getLang("140778"))
    self.ui.m_roundRewardTxt:setString(getLang("5200128"))

    local tabIdx = params and params.index or 1
    if tabIdx == 1 then
        self:onBtnWlRewardClick()
    elseif tabIdx == 2 then
        self:onBtnRankRewardClick()
    elseif tabIdx == 3 then
        self:onBtnRoundRewardClick()
    end
    self.ui.m_wlRewardBtn:setOpacity(0)
    self.ui.m_rankRewardBtn:setOpacity(0)
    self.ui.m_roundRewardBtn:setOpacity(0)
end

function DragonBattleRewardView:onEnter()
    UIComponent:call("showPopupView", 1)
end

function DragonBattleRewardView:onExit()
end

function DragonBattleRewardView:onBtnWlRewardClick()
    self.ui.m_rewardNode:setVisible(true)
    self.ui.m_roundNode:setVisible(false)
    self.ui.m_rankRewardNode:setVisible(false)
    self.ui.m_lblDes:setString(getLang("52139111", self.k14, self.k15))

    local x, y = self.ui.m_wlRewardBtn:getPosition()
    self.ui.m_btnSprite:setPosition(x, y)

    if self.wlRewardNode == nil then
        local viewSize = self.ui.m_rewardNode:getContentSize()
        self.wlRewardNode = Drequire("game.dragonBattle.PersonlyWLRewardNode"):create(viewSize, 1)
        self.ui.m_rewardNode:addChild(self.wlRewardNode)
    end
end

function DragonBattleRewardView:onBtnRankRewardClick()
    self.ui.m_rewardNode:setVisible(false)
    self.ui.m_roundNode:setVisible(false)
    self.ui.m_rankRewardNode:setVisible(true)
    self.ui.m_lblDes:setString(getLang("52139112", self.k16))

    local x, y = self.ui.m_rankRewardBtn:getPosition()
    self.ui.m_btnSprite:setPosition(x, y)

    if self.rankRewardNode == nil then
        local viewSize = self.ui.m_rankNode:getContentSize()
        self.rankRewardNode = Drequire("game.dragonBattle.S8.S8GroupRankRewardNode"):create(viewSize)
        self.ui.m_rankNode:addChild(self.rankRewardNode)
    end
end

function DragonBattleRewardView:onBtnRoundRewardClick()
    self.ui.m_roundNode:setVisible(true)
    self.ui.m_rewardNode:setVisible(false)
    self.ui.m_rankRewardNode:setVisible(false)
    self.ui.m_lblDes:setString(getLang("52139113"))

    local x, y = self.ui.m_roundRewardBtn:getPosition()
    self.ui.m_btnSprite:setPosition(x, y)

    if self.roundNode == nil then
        local viewSize = self.ui.m_roundNode:getContentSize()
        self.roundNode = Drequire("game.dragonBattle.S8.S8RoundRewardNode"):create(viewSize)
        self.ui.m_roundNode:addChild(self.roundNode)
    end
end

return DragonBattleRewardView