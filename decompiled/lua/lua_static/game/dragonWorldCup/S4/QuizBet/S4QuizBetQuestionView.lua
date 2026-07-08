
-- 世界杯S4 竞猜投注view
local S4QuizBetQuestionView = class("S4QuizBetQuestionView", PopupBaseView)

function S4QuizBetQuestionView:create(params)
	local view = S4QuizBetQuestionView.new()
	Drequire("game.dragonWorldCup.S4.QuizBet.S4QuizBetQuestionView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	end
end

function S4QuizBetQuestionView:initView(params)
	self.dwcs4QBCtrl = require("game.dragonWorldCup.S4.QuizBet.S4QuizBetController").getInstance()
	self.params = params
	local str1 = string.format( "%s %s", params.team1.serverId or "",  params.team1.abbr or "")
	local str2 = string.format( "%s %s", params.team2.serverId or "",  params.team2.abbr or "")
	self.ui.m_lblInfo1:setString(str1)
	self.ui.m_lblInfo2:setString(str2)
	self:setAni()
	self:sendCmdGetData()
	return true
end

function S4QuizBetQuestionView:setAni()
	local nodeTbl = self.ui.m_nodeAni2:getChildren()
	for k, v in pairs(nodeTbl or {}) do
		local fadeIn = cc.FadeIn:create(0.5)
		local fadeOut = cc.FadeOut:create(0.3)
		local delay = cc.DelayTime:create(0)
		local seq1 = cc.Sequence:create(fadeIn, delay, fadeOut)
		local seq2 = cc.Sequence:create(fadeOut, delay, fadeIn)
		
		if k % 2 == 0 then
			v:runAction(cc.RepeatForever:create(seq1))
		else
			v:runAction(cc.RepeatForever:create(seq2))
		end
	end
end

function S4QuizBetQuestionView:sendCmdGetData()
	utils.requestServer('worldcup.betDetail', 
	{{"version",CCInteger:create(self.params.version)}, 
	 {"teamId",CCString:create(self.params.team1.allianceId)}}, nil, function ( tbl )
            -- dump(tbl, "worldcup.betDetail", 10)
            self:refreshView(tbl)
	end )
end

function S4QuizBetQuestionView:refreshView(tbl)
	if tbl.question then
		local sourceData = {}
		for k, v in ipairs(tbl.question) do
			v.abbr1 = tbl.abbr1
			v.abbr2 = tbl.abbr2
			v.canBet = tbl.canBet
			v.dialog = self.dwcs4QBCtrl.quizQuestionConfig[k] or ""
			if k == 3 then
				v.left.txt = string.format( "> %s", self.dwcs4QBCtrl.quizQ3Num)
				v.right.txt = string.format( "<= %s", self.dwcs4QBCtrl.quizQ3Num)
			else
				v.left.txt = tbl.abbr1
				v.right.txt = tbl.abbr2
			end
			table.insert(sourceData, #sourceData+1,v)
		end
		 
		self.ui:setTableViewDataSource("m_listTableView", sourceData)
	end
end

function S4QuizBetQuestionView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.sendCmdGetData, "MsgS4QuizBetQuestionView")
end

function S4QuizBetQuestionView:onExit()
	unregisterScriptObserver(self, "MsgS4QuizBetQuestionView")	
end

function S4QuizBetQuestionView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return S4QuizBetQuestionView