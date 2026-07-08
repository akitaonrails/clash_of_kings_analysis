local AncestralTrialTeamCell = class("AncestralTrialTeamCell", cc.TableViewCell)

local TeamMateState = 
{
    Idle = 1, --无状态
    BeAttack = 2, --被攻击
    Dieing = 3, --正在死亡
}

function AncestralTrialTeamCell:create()
    local cell = AncestralTrialTeamCell.new()
    Drequire("game.Battlefield.AncestralTrialTeamCell_ui"):create(cell, 0)
    return cell
end

function AncestralTrialTeamCell:ctor()
    self.state = TeamMateState.Idle
    self.hpSet = {}
    self.playAni = false
end

function AncestralTrialTeamCell:initPro()
    if not self.proBar then
        self.proBar = CCLoadSprite:call("createScale9Sprite", "PRO_hongse.png")
        self.proBar:setPositionX(-100)
        self.proBar:setAnchorPoint(ccp(0, 0.5))
        self.proBar:setVisible(false)
        self.ui.m_proNode:addChild(self.proBar)

        local fadeout = cc.FadeTo:create(0.8, 128)
        local fadein = cc.FadeTo:create(0.8, 255)
        local seq = cc.Sequence:create(fadeout, fadein)
        local forever = cc.RepeatForever:create(seq)
        self.proBar:runAction(forever)
    end
end

function AncestralTrialTeamCell:refreshCell(info, idx)
    self.info = info
    self.ui.m_nameText:setString(info.name)
    self.ui.m_nameText:setColor(cc.c3b(255, 255, 255))

    if info.hp then
        self:refreshHp(info.hp)
    end
end

function AncestralTrialTeamCell:refreshHp(hp)
    for _, hpSp in pairs(self.hpSet) do
        hpSp:setVisible(false)
    end

    for i = 1, atoi(hp) do
        if not self.hpSet[i] then
            local blood = CCLoadSprite:call("createSprite", "PRO_hongse.png")
            blood:setPositionX((i - 1) * 20)
            blood:setScale(4, 3)
            blood:setAnchorPoint(ccp(0, 0.5))
            self.ui.m_bloodNode:addChild(blood)

            self.hpSet[i] = blood
        end

        self.hpSet[i]:setVisible(true)
    end

    if atoi(hp) > 0 and self.proBar then
        self.proBar:setVisible(false)
        self.ui.m_timeText:setString("")
    end
end

function AncestralTrialTeamCell:onEnterFrame()
    local now = getTimeStamp()
    local deadTime = atoi(self.info.deadTime) / 1000
    local reviveTime = atoi(self.info.reviveTime) / 1000
    
    local statePath = "blankFrame.png"

    if now <= deadTime then
        self.state = TeamMateState.Dieing

        self:initPro()

        local duration = BattlefieldController.getInstance().v_ancestralDeadDuation
        local remain = deadTime - now
        local width = 200 * (remain / duration)
        if width > 200 then width = 200 end
        if width < 0 then width = 0 end
        self.proBar:setContentSize(cc.size(width, 18))
        self.proBar:setVisible(true)

        self.ui.m_timeText:setString(format_time(remain))
        -- self.ui.m_timeText:setVisible(true)

        if now <= reviveTime then
            statePath = "pubg_rescue_s.png"
        else
            statePath = "pubg_sos_s.png"
        end
        
        self.playAni = false
    elseif self.info.beAttack == "1" and atoi(self.info.hp) > 0 then
        self.state = TeamMateState.BeAttack

        if self.playAni == false then
            self:playAttackAni()
            self.playAni = true
        end

        statePath = "ICON_HeadFrame_silver_fang.png"
    else
        self.state = TeamMateState.Idle
        self.playAni = false
    end

    if self.state ~= TeamMateState.BeAttack then
        self.ui.m_stateSp:stopAllActions()
        self.ui.m_stateSp:setColor(cc.c3b(255, 255, 255))
    end

    if self.state == TeamMateState.Idle then
        self.ui.m_stateSp:setVisible(false)
    else
        local sf = CCLoadSprite:call("loadResource", statePath)
        if sf then
            self.ui.m_stateSp:setSpriteFrame(sf)
            self.ui.m_stateSp:setVisible(true)
            CCCommonUtilsForLua:setSpriteMaxSize(self.ui.m_stateSp, 30, true)
        end
    end
end

function AncestralTrialTeamCell:playAttackAni()
    local tint1 = cc.TintTo:create(0.5, 255, 35, 35)
    local tint2 = cc.TintTo:create(0.5, 255, 255, 255)
    local seq = cc.Sequence:create(tint1, tint2)
    local forever = cc.RepeatForever:create(seq)
    self.ui.m_stateSp:runAction(forever)
end

function AncestralTrialTeamCell:onClick()
    local mineUid = PlayerInfoController:getUid()
    if self.info.uid == mineUid then 
    
    else
        if self.state == TeamMateState.BeAttack then
            -- AllianceManager:call("openYuanYunView", atoi(self.info.point))
            WorldController:call("getInstance"):setProperty("openTargetIndex", atoi(self.info.point))
        elseif self.state == TeamMateState.Dieing then

        end
    end

    local worldMapView = WorldMapView:call("instance")
    if worldMapView then
        local point = WorldController:call("getPointByIndex", atoi(self.info.point))
        local server = tonumber(GlobalDataCtr.getCurServerId())
        WorldMapView:call("gotoTilePoint1", point, server, false)
    end
end

return AncestralTrialTeamCell