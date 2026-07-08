-- 联盟锦标赛对阵cell
local ConferenceTournamentAgainstCell = class("ConferenceTournamentAgainstCell",
	function()
		return cc.Layer:create()
	end
)

function ConferenceTournamentAgainstCell:create(info, idx)
	local view = ConferenceTournamentAgainstCell.new()
    Drequire("game.ConferenceTournament.ConferenceTournamentAgainstCell_ui"):create(view)
    view:initView(info, idx)
	return view
end

function ConferenceTournamentAgainstCell:initView(info, idx)
    self.ctCtrl = require("game.ConferenceTournament.ConferenceTournamentController").getInstance()
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    registerTouchHandler(self)
    self.info = info
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function ConferenceTournamentAgainstCell:refreshCell(info, idx)
    self.score1 = info.score1
    self.score2 = info.score2
    self.noPlay = info.noPlay
    self.winIndex = info.winIndex
    self.startTime = info.startTime
    local now = WorldController:call("getInstance"):call("getTime")
    if now > atoi(info.lastEndTime) and not string.isNilOrEmpty(info.name) then
        self.ui.m_lbl1:setString(string.format( "#%s",info.serverId))
        self.ui.m_lbl2:setString(info.name)
        self.dbs8Ctrl:setAllianceFlag(info.icon, self.ui.m_nodeFlag, 85)
        self.ui.m_sprFrameBg2:setVisible(self.ctCtrl:getSelfAllianceId() == info.teamId)
        if atoi(info.endTime) > 0 and now > atoi(info.endTime) then
            self.ui.m_sprKing:setVisible(info.isKing)
        end

        self.index = info.index
    end
end

function ConferenceTournamentAgainstCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInside(self.ui.m_sprFrameBg1, x, y) then
        return true
    end
    return false
end

function ConferenceTournamentAgainstCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function ConferenceTournamentAgainstCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if isTouchInsideVis(self.ui.m_sprFrameBg1, x, y) then
        if self.index then
            if self.noPlay then
                LuaController:flyHint("","",getLang("52248402"))
            else
                -- 开战前60秒可进
                local now = WorldController:call("getInstance"):call("getTime")
                local canWatch = self.startTime ~= "" and (now > (atoi(self.startTime) - 60 * 1000)) 
                if canWatch then
                    local data = {
                        index = self.index ,
                        score1 = self.score1 ,
                        score2 = self.score2 ,
                        winIndex = self.winIndex,
                    }
                    local view = Drequire("game.ConferenceTournament.ConferenceTournamentBattleView"):create(data)
                    PopupViewController:addPopupInView(view)
                else
                    LuaController:flyHint("","",getLang("624027"))
                end
            end
        end
    end
end

function ConferenceTournamentAgainstCell:onEnter( ... )

end

function ConferenceTournamentAgainstCell:onExit( ... )

end

return ConferenceTournamentAgainstCell