-- 封赏列表，按贡献值来排列
local AllianceDuelContributionRankView = class("AllianceDuelContributionRankView",
	function()
		return PopupBaseView:create()
	end
)
AllianceDuelContributionRankView.__index = AllianceDuelContributionRankView

function AllianceDuelContributionRankView:create(params)
	local view = AllianceDuelContributionRankView.new()
	Drequire("game.AllianceDuel.AllianceDuelContributionRankView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function AllianceDuelContributionRankView:initView(params)
	self.id = params.id
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self:sendCmdGetData()
	return true
end

function AllianceDuelContributionRankView:sendCmdGetData()
	self.adCtrl:requestData(self.adCtrl:getMsgStr("score"))
end

function AllianceDuelContributionRankView:reloadInfo(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "AllianceDuelContributionRankView:reloadInfo", 10)
	local sourceData = tbl.infos or {}
	for k, v in pairs(sourceData) do
		v.id = self.id
	end
	table.sort(sourceData, function (a, b)
		return tonumber(a.sumScore) > tonumber(b.sumScore)
	end)
	self.ui:setTableViewDataSource("m_listTableView", sourceData)
end

function AllianceDuelContributionRankView:onEnter()
	UIComponent:call("showPopupView", 1)
	local function callback1(params)
		self:reloadInfo(params)
	end
	local handler1 = self:registerHandler(callback1)
	CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MsgAllianceDuelScoreCommand")
	registerScriptObserver(self, self.sendCmdGetData, "MsgAllianceDuelAwardCommand")
end

function AllianceDuelContributionRankView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgAllianceDuelScoreCommand")
	unregisterScriptObserver(self, "MsgAllianceDuelAwardCommand")
end

function AllianceDuelContributionRankView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return AllianceDuelContributionRankView
