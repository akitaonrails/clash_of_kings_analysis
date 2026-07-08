-- 巨龙s8冠军场战绩cell
local DragonBattleS8ChampionRecordPVPCell = class("DragonBattleS8ChampionRecordPVPCell",
	function()
		return cc.Layer:create()
	end
)

function DragonBattleS8ChampionRecordPVPCell:create()
	local view = DragonBattleS8ChampionRecordPVPCell.new()
    Drequire("game.dragonBattle.S8.DragonBattleS8ChampionRecordPVPCell_ui"):create(view)
    view:initView()
	return view
end

function DragonBattleS8ChampionRecordPVPCell:initView()
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
end

function DragonBattleS8ChampionRecordPVPCell:refreshCell(info, idx)
    self.info = info
    self.type = info.type
    if self.type == -1 then
        self.ui.m_nodeInfo:setVisible(false)
        self.ui.m_nodeDes:setVisible(true)
        self.ui.m_lblDes:setString(info.title)
        return
    end
    self.ui.m_nodeInfo:setVisible(true)
    self.ui.m_nodeDes:setVisible(false)
	
    self.idx = idx
    self.index = info.index
    self.matchUuid = info.matchUuid or ""
    local time = info.time or info.fightTime
    self.time = tonumber(time) or 0
    self.allianceId = info.team[1].allianceId
    local playerInfo = GlobalData:call("getPlayerInfo")
    local selfAllianceId = playerInfo:call("getAllianceId")
    local isSelfAlliance = self.dbs8Ctrl:checkIsSelfAlliance(info, selfAllianceId)
    self.ui.m_spr9BgSelf:setVisible(isSelfAlliance)
    self.ui.m_spr9BgOther:setVisible(not isSelfAlliance)
    self.isEnd = atoi(info["end"])
    self.dbs8Ctrl:setAllianceFlag(info.team[1].icon, self.ui.m_leftFlagNode, 90)
    self.dbs8Ctrl:setAllianceFlag(info.team[2].icon, self.ui.m_rightFlagNode, 90)
    self.ui.m_leftKingdom:setString(string.format("#%s",info.team[1].serverId))
    self.ui.m_rightKingdom:setString(string.format("#%s",info.team[2].serverId))
    self.ui.m_leftAlaName:setString(string.format("(%s)",info.team[1].abbr))
    self.ui.m_rightAlaName:setString(string.format("(%s)",info.team[2].abbr))
    self.ui.m_liveTime:setVisible(self.time > 0)
    -- self.ui.m_iconTime:setVisible(self.time > 0)
    local timeStr = string.format( "%s %s",CCCommonUtilsForLua:call("timeStampToYMD", self.time/1000), CCCommonUtilsForLua:call("timeStampToHour", self.time/1000) )
    self.ui.m_liveTime:setString(timeStr)
    local now = LuaController:call("getWorldTime")
    local dataType = info.dataType
    local isFinalSelf = dataType == 3 and self.dbs11Ctrl:getOwnTeamIdx(info) ~= -1
    local showLiveRed = atoi(info["end"]) == 0 and (not isFinalSelf)
    self.ui.m_btnLiveRed:setVisible(showLiveRed)
    local showName = not string.isNilOrEmpty(info.fightType)
    self.ui.m_fightName:setVisible(showName)
    if showName then
        local fightTypeStr = self.dbs11Ctrl:getFightNameByType(info.fightType)
        self.ui.m_fightName:setString(fightTypeStr)
    end
    local anchorPoint = showName and ccp(1,0.5) or ccp(0.5,0.5)
    local timePosX = showName and 500 or 270
    self.ui.m_liveTime:setAnchorPoint(anchorPoint)
    self.ui.m_liveTime:setPositionX(timePosX)
end

function DragonBattleS8ChampionRecordPVPCell:onEnter( ... )

end

function DragonBattleS8ChampionRecordPVPCell:onExit( ... )

end

function DragonBattleS8ChampionRecordPVPCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if self.type ~= -1 and isTouchInsideVis(self.ui.m_spr9Bg, x, y) then
        return true
    end
    return false
end

function DragonBattleS8ChampionRecordPVPCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function DragonBattleS8ChampionRecordPVPCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if self.type ~= -1 
    and isTouchInsideVis(self.ui.m_spr9Bg, x, y) 
    and not isTouchInside(self.ui.m_btnLiveRed, x, y) then
        if self.isEnd == 0 then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("10200539"))
        else
            local view = Drequire("game.dragonBattle.S8.DragonBattleS8MatchDetailView"):create(self.matchUuid, atoi(self.index))
            PopupViewController:addPopupView(view)
        end
    end
end

function DragonBattleS8ChampionRecordPVPCell:onLiveClickRed()
    local now = LuaController:call("getWorldTime")
    if not (now > self.time/1000 and self.time > 0) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52525621"))
        return
    end
    local obCostItem = self.type == 1 and self.dbs8Ctrl.obNormalItem or self.dbs8Ctrl.obSpecialItem
	self.dbs8Ctrl:enterDragonBattle(self.allianceId, true, obCostItem)
end

return DragonBattleS8ChampionRecordPVPCell