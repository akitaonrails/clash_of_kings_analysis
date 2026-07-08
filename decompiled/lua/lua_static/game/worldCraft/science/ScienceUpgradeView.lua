local ScienceUpgradeView = class("ScienceUpgradeView", PopupBaseView)

function ScienceUpgradeView:create(scienceId)
    local view = ScienceUpgradeView.new(scienceId)
    Drequire("game.worldCraft.science.ScienceUpgradeView_ui"):create(view, 1)
    if view:initView() then return view end
end

function ScienceUpgradeView:ctor(scienceId)
    self.scienceId = scienceId
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
end

function ScienceUpgradeView:initView()
    local sData = self.ctrl:getSciDataById(self.scienceId)

    local icon = CCLoadSprite:call("createSprite", sData.icon .. ".png")
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 98, true)
    self.ui.m_iconNode:addChild(icon)
    self.ui.m_nameLabel:setString(getLang(sData.name))
    self.ui.m_desLabel:setString(getLang(sData.description))

    self.ui.m_curLabel:setString(getLang("115803"))
    self.ui.m_nextLabel:setString(getLang("115804"))
    self.ui.m_scoreLabel:setString(getLang("45000754", CC_CMDITOA(self.ctrl.score)))

    self:refreshView()
    registerTouchHandler(self)

    return true
end

function ScienceUpgradeView:refreshView()
    local sData = self.ctrl:getSciDataById(self.scienceId)

    local param = sData.param[atoi(sData.level)]
    self.ui.m_curNumLabel:setString(param)
    
    self.ui.m_cost:setString(CC_CMDITOA(sData.point))

    self.ui.m_upgradeBtn:setEnabled(true)
    self.ui.m_upgradeBtn:setLabelAnchorPoint(ccp(0.5, 0))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, getLang("102104"))
    
    if atoi(sData.level) >= atoi(sData.max_lv) then
        self.ui.m_upgradeBtn:setEnabled(false)
        self.ui.m_upgradeBtn:setLabelAnchorPoint(ccp(0.5, 0.5))
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBtn, getLang("221094"))
        self.ui.m_spritItem:setVisible(false)
        self.ui.m_cost:setVisible(false)
    else
        local nextParam = sData.param[atoi(sData.level) + 1]
        self.ui.m_nextNumLabel:setString(nextParam)
    end

    --积分不够
    if atoi(sData.point) > self.ctrl.score then
        self.ui.m_upgradeBtn:setEnabled(false)
    end

    --科技未解锁
    if self.ctrl:isSciLock(self.scienceId) then
        self.ui.m_upgradeBtn:setEnabled(false)
    end

    --不是队长|科技官
    if not (self.ctrl:isCaptainMe() or self.ctrl:isSciManMe()) then
        self.ui.m_upgradeBtn:setEnabled(false)
    end

    self.ui.m_scoreLabel:setString(getLang("45000754", CC_CMDITOA(self.ctrl.score)))
end

function ScienceUpgradeView:onEnter()
    registerScriptObserver(self, self.refreshView, "msg.craft.science")
end

function ScienceUpgradeView:onExit()
    unregisterScriptObserver(self, "msg.craft.science")
end

function ScienceUpgradeView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then 
        self.touchPoint = ccp(x, y)
        return true
    end

    return false
end

function ScienceUpgradeView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:call("closeSelf")
end

function ScienceUpgradeView:onClickUpgrade()
    self.ctrl:upgradeSci(self.scienceId)
    self.ui.m_upgradeBtn:setEnabled(false)
end

return ScienceUpgradeView