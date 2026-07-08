local ScienceTreeCell = class("ScienceTreeCell", cc.Layer)

function ScienceTreeCell:create(scienceId)
    local cell = ScienceTreeCell.new(scienceId)
    Drequire("game.worldCraft.science.ScienceTreeCell_ui"):create(cell, 0)
    registerTouchHandler(cell)
    cell:refreshCell()
    return cell
end

function ScienceTreeCell:ctor(scienceId)
    self.scienceId = scienceId
    self.ctrl = require("game.worldCraft.battle.WorldCraftController").getInstance()
end

function ScienceTreeCell:refreshCell()
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_particleNode:removeAllChildren()
    self.ui.m_bottomNode:setVisible(true)

    -- CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_bg, false)
    self.ui.m_lockSpr:setVisible(false)
    self.ui.m_newIcon:setVisible(false)
    self.ui.m_timershow:setVisible(false)
    self.ui.m_timecntslabel:setString("")

    local sData = self.ctrl:getSciDataById(self.scienceId)
    local icon = CCLoadSprite:call("createSprite", sData.icon .. ".png")
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 120, true)
    self.ui.m_picNode:addChild(icon)

    local lvStr = string.join("", tostring(sData.level), "/", sData.max_lv)
    self.ui.m_lvLabel:setString(lvStr)
    self.ui.m_nameLabel:setString(getLang(sData.name))

    if self.ctrl:isSciLock(self.scienceId) then
        local lockSp = CCLoadSprite:call("createSprite", "iron_lock.png")
        CCCommonUtilsForLua:call("setSpriteGray", lockSp, true)
        CCCommonUtilsForLua:call("setSpriteGray", icon, true)
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_bg, true)  
    end
end

function ScienceTreeCell:onEnter()
    registerScriptObserver(self, self.refreshCell, "msg.craft.science")
end

function ScienceTreeCell:onExit()
    unregisterScriptObserver(self, "msg.craft.science")
end

function ScienceTreeCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_mainNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end

    return false
end

function ScienceTreeCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end

    -- if self.ctrl:isSciLock(self.scienceId) then
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("165135"))
    -- else
        local upgradeView = Drequire("game.worldCraft.science.ScienceUpgradeView"):create(self.scienceId)
        if upgradeView then
            PopupViewController:addPopupView(upgradeView)
        end
    -- end
end

return ScienceTreeCell