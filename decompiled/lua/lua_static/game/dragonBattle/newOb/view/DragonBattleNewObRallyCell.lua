local DragonBattleNewObRallyCell = class("DragonBattleNewObRallyCell", cc.Layer)

function DragonBattleNewObRallyCell:create()
    local cell = DragonBattleNewObRallyCell.new()
    Drequire("game.dragonBattle.DragonBattleOBRallyCell_ui"):create(cell, 0)
    return cell
end

function DragonBattleNewObRallyCell:ctor()
    self.ctl = require("game.dragonBattle.newOb.DragonBattleOBController").getInstance()
end

function DragonBattleNewObRallyCell:refreshCell(info, idx)
    self.info = info

    local pointId = self.info.targetId
    local name = self.ctl:getBuildNameByPointId(pointId)
    self.ui.m_nameTxt:setString(name)

    local point = WorldController:call('getPointByIndex', atoi(pointId))
    self.ui.m_posTxt:setString("(" .. point.x .. "," .. point.y .. ")")

    --超级用黄色
    if atoi(self.info.super) == 1 then
        self.ui.m_nameTxt:setColor(cc.c3b(236, 220, 170))
        self.ui.m_posTxt:setColor(cc.c3b(236, 220, 170))
        self.ui.m_timeTxt:setColor(cc.c3b(236, 220, 170))
    else
        self.ui.m_nameTxt:setColor(cc.c3b(255, 255, 255))
        self.ui.m_posTxt:setColor(cc.c3b(255, 255, 255))
        self.ui.m_timeTxt:setColor(cc.c3b(255, 255, 255))
    end
end

function DragonBattleNewObRallyCell:getTeamId()
    return self.info.teamId
end

function DragonBattleNewObRallyCell:onEnterFrame()
    local now = GlobalData:call("getTimeStamp")
    local remain = atoi(self.info.marchStartTime) / 1000 - now
    if remain > 0 then
        self.ui.m_timeTxt:setVisible(true)
        self.ui.m_timeTxt:setString(CC_SECTOA(remain))
    else
        self.ui.m_timeTxt:setVisible(false)
    end
end

function DragonBattleNewObRallyCell:onEnter()
    self:onEnterFrame()
    local function updatefunc (dt) self:onEnterFrame(dt) end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function DragonBattleNewObRallyCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

return DragonBattleNewObRallyCell