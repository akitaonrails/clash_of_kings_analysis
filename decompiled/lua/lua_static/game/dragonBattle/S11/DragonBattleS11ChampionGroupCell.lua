-- s11冠军场小组详情页单元
local DragonBattleS11ChampionGroupCell = class("DragonBattleS11ChampionGroupCell", function()
    return cc.Layer:create()
end)

function DragonBattleS11ChampionGroupCell:create()
    local view = DragonBattleS11ChampionGroupCell.new()
    Drequire("game.dragonBattle.S11.DragonBattleS11ChampionGroupCell_ui"):create(view, 0)
    view:initView()
    return view
end

function DragonBattleS11ChampionGroupCell:initView()
    self.dbs8ShopCtrl = require("game.dragonBattle.S8.shop.DragonBattleS8ShopController").getInstance()
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function DragonBattleS11ChampionGroupCell:refreshCell(data, idx)
    self.data = data
    if data and not table.isNilOrEmpty(data.alliance) then 
        local info = data.alliance
        self.ui.m_indexTxt:setString(info.dragonBattleRank)
        self.ui.m_kingdomTxt:setString(string.format("#%s", info.serverId))
        self.ui.m_abbrTxt:setString(info.abbr)
        local icon = info.icon or "Allance_flay"
        icon = icon .. ".png"
        local scaleNum = string.isNilOrEmpty(info.icon) and 0.4 or 0.55
        self.ui.m_flagNode:removeAllChildren(true)
        local flag = AllianceFlagPar:call("create", icon)
        flag:setScale(scaleNum)
        self.ui.m_flagNode:addChild(flag)
        -- self.ui.m_sprItem:setSpriteFrame(utils.getSafeSpriteFrame(self.dbs8ShopCtrl:getCurrenceIcon(2), "icon_item36009414.png"))
        -- self.ui.m_numTxt:setString(info.teamProperty)
        -- self.ui.m_winTxt:setString(info.winTimes)
        -- self.ui.m_scoreTxt:setString(info.totalScore)
    end
end

function DragonBattleS11ChampionGroupCell:onTouchBegan(x, y)
    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function DragonBattleS11ChampionGroupCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end  

    if table.isNilOrEmpty(self.data) then return end
    if table.isNilOrEmpty(self.data.alliance) then return end
    local allianceInfo = self.data.alliance
    local params = {infoType=2,allianceInfo=allianceInfo}
    view = Drequire("game.dragonBattle.S11.DragonBattleS11AgainstInfoView"):create(params)
    if view then 
		PopupViewController:addPopupView(view)
	end
end

return DragonBattleS11ChampionGroupCell