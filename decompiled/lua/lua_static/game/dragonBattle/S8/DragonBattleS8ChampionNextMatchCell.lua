-- 巨龙s8淘汰赛对战cell
local DragonBattleS8ChampionNextMatchCell = class("DragonBattleS8ChampionNextMatchCell",
	function()
		return cc.Layer:create()
	end
)

function DragonBattleS8ChampionNextMatchCell:create()
	local view = DragonBattleS8ChampionNextMatchCell.new()
    Drequire("game.dragonBattle.S8.DragonBattleS8ChampionNextMatchCell_ui"):create(view)
    view:initView()
	return view
end

function DragonBattleS8ChampionNextMatchCell:initView()
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
end

function DragonBattleS8ChampionNextMatchCell:refreshCell(info, idx)
	self.info = info
    self.idx = idx
    self.index = info.index
    self.time = tonumber(info.fightTime) or 0
    self.allianceId = info.team[1].allianceId
    self.dbs8Ctrl:setAllianceFlag(info.team[1].icon, self.ui.m_leftFlagNode, 110)
    self.dbs8Ctrl:setAllianceFlag(info.team[2].icon, self.ui.m_rightFlagNode, 110)
    self.ui.m_leftKingdom:setString(string.format("#%s",info.team[1].serverId))
    self.ui.m_rightKingdom:setString(string.format("#%s",info.team[2].serverId))
    self.ui.m_leftAlaName:setString(string.format("(%s)",info.team[1].abbr))
    self.ui.m_rightAlaName:setString(string.format("(%s)",info.team[2].abbr))
    self.ui.m_liveTime:setVisible(self.time > 0)
    self.ui.m_iconTime:setVisible(self.time > 0)
    local timeStr = string.format( "%s %s",CCCommonUtilsForLua:call("timeStampToYMD", self.time/1000), CCCommonUtilsForLua:call("timeStampToHour", self.time/1000) )
    self.ui.m_liveTime:setString(timeStr)
    local now = LuaController:call("getWorldTime")
    self.ui.m_btnLiveRed:setVisible(atoi(info["end"] == 0) and now > self.time/1000 and self.time > 0)
end

function DragonBattleS8ChampionNextMatchCell:onEnter( ... )

end

function DragonBattleS8ChampionNextMatchCell:onExit( ... )

end

function DragonBattleS8ChampionNextMatchCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInsideVis(self.ui.m_spr9Bg, x, y) then
        return true
    end
    return false
end

function DragonBattleS8ChampionNextMatchCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function DragonBattleS8ChampionNextMatchCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if isTouchInsideVis(self.ui.m_spr9Bg, x, y) 
    and not isTouchInside(self.ui.m_btnLiveRed, x, y) then
        -- local now = LuaController:call("getWorldTime")
        -- if self.time/1000 > now then
        --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("624027"))
        -- else
        --     local view = Drequire("game.dragonBattle.S8.DragonBattleS8MatchDetailView"):create(atoi(self.index))
        --     PopupViewController:addPopupView(view)
        -- end
    end
end

function DragonBattleS8ChampionNextMatchCell:onLiveClickRed()
    self.dbs8Ctrl:enterDragonBattle(self.allianceId ,true, self.dbs8Ctrl.obSpecialItem)
end

return DragonBattleS8ChampionNextMatchCell