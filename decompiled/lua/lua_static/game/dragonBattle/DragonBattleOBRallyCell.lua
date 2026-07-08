local DragonBattleOBRallyCell = class("DragonBattleOBRallyCell", cc.Layer)
local DBTerritorialWarCarriageController = require("game.dragonBattle.S11DBTerritorialWar.DBTerritorialWarCarriageController")

function DragonBattleOBRallyCell:create()
    local cell = DragonBattleOBRallyCell.new()
    Drequire("game.dragonBattle.DragonBattleOBRallyCell_ui"):create(cell, 0)
    return cell
end

function DragonBattleOBRallyCell:ctor()
    self.ctl = require("game.dragonBattle.DragonBattleOBController").getInstance()
end

function DragonBattleOBRallyCell:refreshCell(info, idx)
    self.info = info

    local pointId = self.info.targetId
    local name = self.ctl:getBuildNameByPointId(pointId)
    local point = WorldController:call('getPointByIndex', atoi(pointId))
    if not string.isNilOrEmpty(self.info.carriageUuid) then
        local marchInfo = DBTerritorialWarController:getInstance().carrCtl:getMarchInfo(self.info.carriageUuid)
        if marchInfo then
            local isBig = marchInfo.m_data.isBig
            name = getLang( DBTerritorialWarController:getInstance():getCarriageNameAndDesc(isBig) )
            point = DBTerritorialWarController:getInstance().carrCtl:getDBTWCarriagePos(nil,self.info)
        end
    end
    self.ui.m_nameTxt:setString(name)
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

function DragonBattleOBRallyCell:getTeamId()
    return self.info.teamId
end

function DragonBattleOBRallyCell:onEnterFrame()
    local now = GlobalData:call("getTimeStamp")
    local remain = atoi(self.info.marchStartTime) / 1000 - now
    if remain > 0 then
        self.ui.m_timeTxt:setVisible(true)
        self.ui.m_timeTxt:setString(CC_SECTOA(remain))
    else
        self.ui.m_timeTxt:setVisible(false)
    end
end

function DragonBattleOBRallyCell:onEnter()
    self:onEnterFrame()
    local function updatefunc (dt) self:onEnterFrame(dt) end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(updatefunc, 1.0, false)
end

function DragonBattleOBRallyCell:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

return DragonBattleOBRallyCell