--[[
    CrownResonateCell
    神器共鸣-Cell
]]

local Utils = Drequire('game.formationTrain.utils.Utils')

local CrownResonateCell = class("CrownResonateCell", cc.Layer)

function CrownResonateCell:create(idx)
    local view = CrownResonateCell.new()
    Drequire("game.crown.CrownResonateCell_ui"):create(view, 0)
    if view and view:initView() then
        return view
    end
end

function CrownResonateCell:initView()
    HeroBadgeController:getInstance():loadBadgeRes()

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)

    self.m_crownManager = require("game.crown.CrownManager")

    return true
end

function CrownResonateCell:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if touchInside(self.ui.m_crownNode, x, y) and touchInside(self.m_tableView, x, y) then
        return true
    end

    return false
end

function CrownResonateCell:onTouchMoved(x, y)

end

function CrownResonateCell:onTouchEnded(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end
    if touchInside(self.ui.m_crownNode, x, y) then
        if self.m_crownData.state == self.m_crownManager.crownState_notHave then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("165135")) --165135=未解锁
            return
        end

        self.m_parentView:onSelectCrown(self.m_index)
    end
end

function CrownResonateCell:refreshCell(param, idx)
    self.ui.m_effectUp:setVisible(false)
    self.m_index = param.index
    self.m_crownData = param.crownData
    self.m_parentView = param.parentView
    self.m_tableView = param.tableView

    local crownSmallPic = self.m_crownManager.getCrownSmallPic(self.m_crownData.crown_id)
    local picFrame = CCLoadSprite:call("getSF", crownSmallPic)
    if picFrame then
        local pic = cc.Sprite:createWithSpriteFrame(picFrame)
        self.ui.m_nodePic:addChild(pic)
        CCCommonUtilsForLua:call("setSpriteGray", pic, self.m_crownData.state == self.m_crownManager.crownState_notHave)
    end

    self.ui.m_resonateLabel:setString(string.format("%.2f%%", atoi(self.m_crownData.resonance)))
    self.ui.m_lockSprite:setVisible(self.m_crownData.state == self.m_crownManager.crownState_notHave)
    self:refreshSelect()
end

function CrownResonateCell:refreshSelect()
    local active = self.m_index == self.m_parentView.m_selIndex
    self.ui.m_sprActive:setVisible(active)
    self.ui.m_sprNormal:setVisible(not active)
end

function CrownResonateCell:showUpSpine(params)
    if not self.m_crownData then
        return
    end

    local crown_id = params:getCString()

    if crown_id == self.m_crownData.crownId then
        if not self.m_spinUp then
            self.m_particleUp = Utils.createParticle('upgradexx')
            self.ui.m_effectUp:addChild(self.m_particleUp)

            self.m_spinUp = Utils.createSpine('sk_badge_upgrade', nil,'sk_badge_upgrade')
            if not self.m_spinUp then
                return
            end
            self.ui.m_effectUp:addChild(self.m_spinUp)
        end
        self.ui.m_effectUp:setVisible(true)
        self.m_spinUp:setAnimation(0, '1jiantou', false)
        self.m_particleUp:resetSystem()
    end
end

function CrownResonateCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "CrownResonateCell:refreshSelect")
    registerScriptObserver(self, self.showUpSpine, "CrownResonateCell:showUpSpine")
end

function CrownResonateCell:onExit()
    unregisterScriptObserver(self, "CrownResonateCell:refreshSelect")
    registerScriptObserver(self, "CrownResonateCell:showUpSpine")
end

return CrownResonateCell