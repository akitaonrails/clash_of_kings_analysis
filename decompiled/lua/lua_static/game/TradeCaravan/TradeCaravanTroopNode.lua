local TradeCaravanTroopNode = class("TradeCaravanTroopNode", function()
    return cc.Node:create()
end)

function TradeCaravanTroopNode:create(uuid, excludeData)
    CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
	local view = TradeCaravanTroopNode.new()
    Drequire("game.TradeCaravan.TradeCaravanTroopNode_ui"):create(view)
    view:initView(uuid, excludeData)
	return view
end

function TradeCaravanTroopNode:ctor()
    self.m_soldierNum = 0
    self.m_canTouch = false
    self.m_ctrl = require("game.TradeCaravan.TradeCaravanController").getInstance()
end

function TradeCaravanTroopNode:initView(uuid, excludeData)
    self:setCanTouch(true)
    
    self.m_uuid = uuid
    self.m_excludeData = excludeData
    self:refreshTroopChange(uuid)

    local spine = self.m_ctrl:createAnimation("sk_trade_oLegend_effect.atlas", "sk_trade_oLegend_effect.json")
    if spine then
        self.m_spine = spine
        self.ui.m_nodeSpine:addChild(spine)
    end
end

function TradeCaravanTroopNode:refreshTroopChange(uuid)
    self.m_uuid = uuid
    local data = self.m_ctrl:getCaravanTroopData(uuid, self.m_ctrl:getActivityIndex())
    if not data then
        self:refreshNum(0)
        self.ui.m_lbPower:setString("0")
        return
    end
    self:refreshTroopUI(data)
end

function TradeCaravanTroopNode:setUuid(uuid)
    self.m_uuid = uuid
end

function TradeCaravanTroopNode:refreshNum(num, setColor)
    self.ui.m_lbNum:setString(CC_CMDITOA(num))
    if num == 0 and setColor then
        self.ui.m_lbNum:setColor(cc.c3b(255, 0, 0))
        if self.m_spine then
            self.m_spine:setAnimation(0, "animation", false)
        end
    else
        self.ui.m_lbNum:setColor(cc.c3b(233, 220, 178))
    end
end

function TradeCaravanTroopNode:refreshTroopUI(data)
    local num = 0
    if data.soldiers then
        for index, value in pairs(data.soldiers) do
            num = num + value
        end
    end
    local setColor = false
    self:setHeroIcon(data.formatHeroId)
    if data.formatHeroId and data.formatHeroId ~= "" then
        setColor = true
    end
    self:setDragon(data.formatDragonUUid)
    if data.formatDragonUUid and data.formatDragonUUid ~= "" then
        setColor = true
    end
    self:setBattleBook(data.battleBookUuid)
    if data.battleBookUuid and data.battleBookUuid ~= "" then
        setColor = true
    end
    self:refreshNum(num, setColor)
    if data.troopPower then
        self.ui.m_lbPower:setString(CC_CMDITOA(data.troopPower))
    else
        self.ui.m_lbPower:setString("0")
    end

    self.m_soldierNum = num
end

function TradeCaravanTroopNode:getSoldierNum()
    return self.m_soldierNum
end

function TradeCaravanTroopNode:setHeroIcon(id)
    self.ui.m_spHeroBg:removeAllChildren()
    if id and id ~= "" then
        local HeroManager = require("game.hero.HeroManager")
        local herodata = HeroManager.getHeroInfoById(id)
        local picName = CCCommonUtilsForLua:getPropByIdGroup("general_base",id, "pic")..".png"
        local headIcon = CCLoadSprite:call("createSprite", picName)
        headIcon:setAnchorPoint(cc.p(0.5, 0.5))
        headIcon:setScale(0.5)
        local size = self.ui.m_spHeroBg:getContentSize()
        headIcon:setPosition(cc.p(size.width / 2, size.height / 2))
        self.ui.m_spHeroBg:addChild(headIcon)
        if self.m_canTouch then
            self.ui.m_spJia1:setVisible(false)
        end
        self.ui.m_spKong1:setVisible(false)
    else
        if self.m_canTouch then
            self.ui.m_spJia1:setVisible(true)
        end
        self.ui.m_spKong1:setVisible(true)
    end
end

function TradeCaravanTroopNode:setDragon(dragonUuid)
    self.ui.m_spDragonBg:removeAllChildren()
    if dragonUuid and dragonUuid ~= "" then
        local dragonInfo = DragonController:call("getDragonInfoByUuid", dragonUuid)
        local picName = dragonInfo:call("getHeadPic")
        local headIcon = CCLoadSprite:call("createSprite", picName)
        headIcon:setAnchorPoint(cc.p(0.5, 0.5))
        headIcon:setScale(0.5)
        local size = self.ui.m_spDragonBg:getContentSize()
        headIcon:setPosition(cc.p(size.width / 2, size.height / 2))
        self.ui.m_spDragonBg:addChild(headIcon)
        if self.m_canTouch then
            self.ui.m_spJia2:setVisible(false)
        end
        self.ui.m_spKong2:setVisible(false)
    else
        if self.m_canTouch then
            self.ui.m_spJia2:setVisible(true)
        end
        self.ui.m_spKong2:setVisible(true)
    end
end

function TradeCaravanTroopNode:setBattleBook(battleBookUuid)
    self.ui.m_spBookBg:removeAllChildren()
    if battleBookUuid and battleBookUuid ~= "" then
        local headIcon = CCLoadSprite:call("createSprite", "zhanjishu_icon.png")
        headIcon:setAnchorPoint(cc.p(0.5, 0.5))
        headIcon:setScale(0.6)
        local size = self.ui.m_spBookBg:getContentSize()
        headIcon:setPosition(cc.p(size.width / 2, size.height / 2))
        self.ui.m_spBookBg:addChild(headIcon)
        if self.m_canTouch then
            self.ui.m_spJia3:setVisible(false)
        end
        self.ui.m_spKong3:setVisible(false)
    else
        if self.m_canTouch then
            self.ui.m_spJia3:setVisible(true)
        end
        self.ui.m_spKong3:setVisible(true)
    end
end

function TradeCaravanTroopNode:setCanTouch(canTouch)
    self.m_canTouch = canTouch
end

function TradeCaravanTroopNode:onSetTroop()
    if not self.m_canTouch then
        return
    end
    if not self.m_uuid or self.m_uuid == "" then
        return
    end
    self.m_ctrl:showRacingChangeSoldier(self.m_uuid, self.m_ctrl:getActivityIndex(), self.m_excludeData)
end

function TradeCaravanTroopNode:onClickBtn1()
    self:onSetTroop()
end

function TradeCaravanTroopNode:onClickBtn2()
    self:onSetTroop()
end

function TradeCaravanTroopNode:onClickBtn3()
    self:onSetTroop()
end

function TradeCaravanTroopNode:getNodeSize()
    return cc.size(615, 245)
end

return TradeCaravanTroopNode