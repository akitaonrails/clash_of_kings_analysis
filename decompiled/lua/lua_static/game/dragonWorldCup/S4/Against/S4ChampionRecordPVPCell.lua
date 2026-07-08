-- 世界杯S4冠军场战绩cell
local S4ChampionRecordPVPCell = class("S4ChampionRecordPVPCell",
	function()
		return cc.Layer:create()
	end
)

function S4ChampionRecordPVPCell:create()
	local view = S4ChampionRecordPVPCell.new()
    Drequire("game.dragonWorldCup.S4.Against.S4ChampionRecordPVPCell_ui"):create(view)
    view:initView()
	return view
end

function S4ChampionRecordPVPCell:initView()
    self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
end

function S4ChampionRecordPVPCell:refreshCell(info, idx)
	self.info = info
    self.idx = idx
    self.index = info.index
    self.matchUuid = info.matchUuid or ""
    self.time = tonumber(info.time) or 0
    self.allianceId = info.team[1].allianceId
    self.dwcs4Ctrl:setAllianceFlag(info.team[1].icon, self.ui.m_leftFlagNode, 90)
    self.dwcs4Ctrl:setAllianceFlag(info.team[2].icon, self.ui.m_rightFlagNode, 90)
    self.ui.m_leftKingdom:setString(string.format("#%s",info.team[1].serverId))
    self.ui.m_rightKingdom:setString(string.format("#%s",info.team[2].serverId))
    self.ui.m_leftAlaName:setString(string.format("(%s)",info.team[1].abbr))
    self.ui.m_rightAlaName:setString(string.format("(%s)",info.team[2].abbr))
    self.ui.m_liveTime:setVisible(self.time > 0)
    self.ui.m_iconTime:setVisible(self.time > 0)
    local timeStr = string.format( "%s %s",CCCommonUtilsForLua:call("timeStampToYMD", self.time/1000), CCCommonUtilsForLua:call("timeStampToHour", self.time/1000) )
    self.ui.m_liveTime:setString(timeStr)
    self.ui.m_btnLiveRed:setVisible(false)
end

function S4ChampionRecordPVPCell:onEnter( ... )

end

function S4ChampionRecordPVPCell:onExit( ... )

end

function S4ChampionRecordPVPCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInsideVis(self.ui.m_spr9Bg, x, y) then
        return true
    end
    return false
end

function S4ChampionRecordPVPCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function S4ChampionRecordPVPCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if isTouchInsideVis(self.ui.m_spr9Bg, x, y) 
    and not isTouchInside(self.ui.m_btnLiveRed, x, y) then
        local view = Drequire("game.dragonWorldCup.S4.Against.S4MatchDetailView"):create(self.matchUuid, atoi(self.index))
        PopupViewController:addPopupView(view)
    end
end

function S4ChampionRecordPVPCell:onLiveClickRed()
	self.dbs8Ctrl:enterDragonBattle(self.allianceId, true, self.dwcs4Ctrl.obNormalItem)
end

return S4ChampionRecordPVPCell