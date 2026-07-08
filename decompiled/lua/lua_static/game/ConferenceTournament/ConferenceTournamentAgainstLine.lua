-- 联盟锦标赛对阵线
local ConferenceTournamentAgainstLine = class("ConferenceTournamentAgainstLine",
	function()
		return cc.Layer:create()
	end
)

function ConferenceTournamentAgainstLine:create(info)
	local view = ConferenceTournamentAgainstLine.new()
    Drequire("game.ConferenceTournament.ConferenceTournamentAgainstLine_ui"):create(view)
    view:initView(info)
	return view
end

function ConferenceTournamentAgainstLine:initView(info)
    self.ctCtrl = require("game.ConferenceTournament.ConferenceTournamentController").getInstance()
	self.info = info
    self.type = info.type
    self.ui[string.format("m_node%sBase", self.type)]:setVisible(true)
    if self.info.dir == 1 then
        self.ui[string.format("m_node%sBase", self.type)]:setScaleY(-1)
        self.ui[string.format("m_node%sRight", self.type)]:setScaleY(-1)
        self.ui[string.format("m_node%sLeft", self.type)]:setScaleY(-1)
        self.ui.m_lblDes:setPositionY(-10)
        self.ui.m_sprVs:setPositionY(-10)
    end
end

function ConferenceTournamentAgainstLine:refreshCell(info)
    local now = WorldController:call("getInstance"):call("getTime")
    if atoi(info.endTime) > 0 and atoi(info.startTime) > 0 then
        if now > atoi(info.endTime) then
            self.ui.m_lblDes:setString(info.des)
            self.ui[string.format("m_node%sRight", self.type)]:setVisible(info.isWin == 2)
            self.ui[string.format("m_node%sLeft", self.type)]:setVisible(info.isWin == 1)
        elseif now > atoi(info.startTime) then
            self.ui.m_sprVs:setVisible(true)
        else
            self.ui.m_sprVs:setVisible(false)
        end
    else
        self.ui.m_sprVs:setVisible(false)
    end
end

function ConferenceTournamentAgainstLine:onEnter( ... )

end

function ConferenceTournamentAgainstLine:onExit( ... )

end

return ConferenceTournamentAgainstLine