-- 世界杯S4 龙鳞币明细 cell
local S4QuizBetItemDetailCell = class("S4QuizBetItemDetailCell",
	function()
		return cc.Layer:create()
	end
)

function S4QuizBetItemDetailCell:create(idx)
	local cell = S4QuizBetItemDetailCell.new()
	Drequire("game.dragonWorldCup.S4.QuizBet.S4QuizBetItemDetailCell_ui"):create(cell)
	return cell
end

function S4QuizBetItemDetailCell:refreshCell(data, idx)
	local time = tonumber(data.time) or 0
	local timeStr = string.format( "%s %s",CCCommonUtilsForLua:call("timeStampToYMD", time/1000), CCCommonUtilsForLua:call("timeStampToHour", time/1000) )
	self.ui.m_desLabel1:setString(timeStr)
	self.ui.m_desLabel2:setString(string.format( "%s %s %s VS %s %s",getLang("10200678"), data.team1.serverId or "",  data.team1.abbr or "", data.team2.serverId or "", data.team2.abbr or ""))
	
	self.ui.m_desLabel3:setString(data.change or "")
	if atoi(data.change) >= 0 then
		self.ui.m_desLabel3:setColor(cc.c3b(0,255,0))
	else
		self.ui.m_desLabel3:setColor(cc.c3b(255,0,0))
	end
	self.ui.m_bg:setVisible(idx % 2 == 1)
end

function S4QuizBetItemDetailCell:onEnter( ... )

end

function S4QuizBetItemDetailCell:onExit( ... )

end

return S4QuizBetItemDetailCell