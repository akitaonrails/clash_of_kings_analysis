-- 巨龙s8 龙鳞币明细 cell
local DragonBattleS8QuizBetItemDetailCell = class("DragonBattleS8QuizBetItemDetailCell",
	function()
		return cc.Layer:create()
	end
)

function DragonBattleS8QuizBetItemDetailCell:create(idx)
	local cell = DragonBattleS8QuizBetItemDetailCell.new()
	Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetItemDetailCell_ui"):create(cell)
	return cell
end

function DragonBattleS8QuizBetItemDetailCell:refreshCell(data, idx)
	local time = tonumber(data.time) or 0
	local timeStr = string.format( "%s %s",CCCommonUtilsForLua:call("timeStampToYMD", time/1000), CCCommonUtilsForLua:call("timeStampToHour", time/1000) )
	self.ui.m_desLabel1:setString(timeStr)
	if data.type == "1" then  --场次投注
		self.ui.m_desLabel2:setString(string.format( "%s %s %s VS %s %s",getLang("10200678"), data.team1.serverId or "",  data.team1.abbr or "", data.team2.serverId or "", data.team2.abbr or ""))
	else -- 冠军投注
		self.ui.m_desLabel2:setString(getLang("10200680"))
	end
	
	self.ui.m_desLabel3:setString(data.change or "")
	if atoi(data.change) >= 0 then
		self.ui.m_desLabel3:setColor(cc.c3b(0,255,0))
	else
		self.ui.m_desLabel3:setColor(cc.c3b(255,0,0))
	end
	self.ui.m_bg:setVisible(idx % 2 == 1)
end

function DragonBattleS8QuizBetItemDetailCell:onEnter( ... )

end

function DragonBattleS8QuizBetItemDetailCell:onExit( ... )

end

return DragonBattleS8QuizBetItemDetailCell