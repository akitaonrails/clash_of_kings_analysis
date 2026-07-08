 -- 竞猜排行榜view
local QuizBetRankView = class("QuizBetRankView",
	function()
		return PopupBaseView:create()
	end
)
QuizBetRankView.__index = QuizBetRankView

function QuizBetRankView:create()
	local view = QuizBetRankView.new()
	Drequire("game.CommonPopup.QuizBet.view.QuizBetRankView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function QuizBetRankView:initView()
	self.qbCtrl = require("game.CommonPopup.QuizBet.QuizBetController").getInstance()
	self.dialogTbl = self.qbCtrl.betDialogTbl[3] or {}
	self.ui.m_titleTxt:setString(getLang(self.dialogTbl[1]))
	self.qbCtrl:reqGameGambleRank()
	return true
end

function QuizBetRankView:reloadInfo(tbl)
	local sourceData = tbl.ranks or {}
	self.ui:setTableViewDataSource("m_listTableView", sourceData)
end

function QuizBetRankView:onEnter()
	UIComponent:call("showPopupView", 1)
	gNotifierCenter:listen("MsgQuizBetUpdateRankView", self.reloadInfo, self)
end

function QuizBetRankView:onExit()
	gNotifierCenter:ignoreScope(self)
end

function QuizBetRankView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return QuizBetRankView
