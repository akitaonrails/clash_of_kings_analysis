-- 巨龙s8 竞猜主界面cell
local DragonBattleS8QuizBetMainCell = class("DragonBattleS8QuizBetMainCell",
	function()
		return cc.Layer:create()
	end
)


function DragonBattleS8QuizBetMainCell:create(idx)
	local cell = DragonBattleS8QuizBetMainCell.new()
	Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetMainCell_ui"):create(cell)
	return cell
end

function DragonBattleS8QuizBetMainCell:refreshCell(data, idx)
	self.ui.m_desLabel1:setString(string.format( "%s %s", data.team1.serverId or "",  data.team1.abbr or ""))
	self.ui.m_desLabel2:setString(string.format( "%s %s", data.team2.serverId or "", data.team2.abbr or ""))
	self.ui.m_bg:setVisible(idx % 2 == 1)
	self.ui.m_btnResult:setVisible(false)
	self.ui.m_btnBet:setVisible(false)
	self.ui.m_btnResult:setEnabled(false)
	self.ui.m_btnBet:setEnabled(false)
	if atoi(data.curVersion) > atoi(data.version) then
		self.ui.m_btnResult:setVisible(true)
		if data.result == "1" then
			self.ui.m_btnResult:setEnabled(true)
		end
	elseif atoi(data.curVersion) == atoi(data.version) then
		if data.result == "1" then
			self.ui.m_btnResult:setVisible(true)
			self.ui.m_btnResult:setEnabled(true)
		else
			self.ui.m_btnBet:setVisible(true)
			self.ui.m_btnBet:setEnabled(true)
		end
	else
		self.ui.m_btnBet:setVisible(true)
	end
	self.params = data
end

function DragonBattleS8QuizBetMainCell:onClickBetBtn()
	local view = Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetQuestionView"):create(self.params)
	PopupViewController:addPopupView(view)
end

function DragonBattleS8QuizBetMainCell:onClickResultBtn()
	local view = Drequire("game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetQuestionView"):create(self.params)
	PopupViewController:addPopupView(view)
end

function DragonBattleS8QuizBetMainCell:onEnter( ... )

end

function DragonBattleS8QuizBetMainCell:onExit( ... )

end

return DragonBattleS8QuizBetMainCell