-- 世界杯S4淘汰赛对战cell
local S4ChampionNextMatchCell = class("S4ChampionNextMatchCell",
	function()
		return cc.Layer:create()
	end
)

function S4ChampionNextMatchCell:create()
	local view = S4ChampionNextMatchCell.new()
    Drequire("game.dragonWorldCup.S4.Against.S4ChampionNextMatchCell_ui"):create(view)
    view:initView()
	return view
end

function S4ChampionNextMatchCell:initView()
    self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
end

function S4ChampionNextMatchCell:refreshCell(info, idx)
	self.info = info
    self.idx = idx
    self.index = info.index
    self.matchUuid = info.matchUuid or ""
    self.fightBeginTime = tonumber(info.fightBeginTime) or 0
    self.fightEndTime = tonumber(info.fightEndTime) or 0
    self.allianceId = info.team[1].allianceId
    self.dwcs4Ctrl:setAllianceFlag(info.team[1].icon, self.ui.m_leftFlagNode, 90)
    self.dwcs4Ctrl:setAllianceFlag(info.team[2].icon, self.ui.m_rightFlagNode, 90)
    self.ui.m_leftKingdom:setString(string.format("#%s",info.team[1].serverId))
    self.ui.m_rightKingdom:setString(string.format("#%s",info.team[2].serverId))
    self.ui.m_leftAlaName:setString(string.format("(%s)",info.team[1].abbr))
    self.ui.m_rightAlaName:setString(string.format("(%s)",info.team[2].abbr))
    self.ui.m_liveTime:setVisible(self.fightBeginTime > 0)
    self.ui.m_iconTime:setVisible(self.fightBeginTime > 0)
    local timeStr = string.format( "%s %s",CCCommonUtilsForLua:call("timeStampToYMD", self.fightBeginTime/1000), CCCommonUtilsForLua:call("timeStampToHour", self.fightBeginTime/1000) )
    self.ui.m_liveTime:setString(timeStr)
    local now = LuaController:call("getWorldTime") * 1000
    self.ui.m_btnLiveRed:setVisible(now >= self.fightBeginTime and now < self.fightEndTime)
end

function S4ChampionNextMatchCell:onEnter( ... )

end

function S4ChampionNextMatchCell:onExit( ... )

end

function S4ChampionNextMatchCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInsideVis(self.ui.m_spr9Bg, x, y) then
        return true
    end
    return false
end

function S4ChampionNextMatchCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function S4ChampionNextMatchCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
end

function S4ChampionNextMatchCell:onLiveClickRed()
	self.dwcs4Ctrl:enterDragonBattle(self.allianceId, true, self.dwcs4Ctrl.obNormalItem)
end

return S4ChampionNextMatchCell