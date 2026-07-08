-- 新海域历届海域之王界面
local SeaWarKingHistoryView = class("SeaWarKingHistoryView", PopupBaseView)

function SeaWarKingHistoryView:create(params)
	local view = SeaWarKingHistoryView.new()
	Drequire("game.seaWar.king.SeaWarKingHistoryView_ui"):create(view, 0)
	view:initView(params)
	return view
end

function SeaWarKingHistoryView:initView(params)
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	self.ui.m_lblTeamInfo:setString(string.format("%s:%s", _lang("52045343"), string.upper(self.swCtrl.curGroup)))
	self.swCtrl:requestKingHistory()
end

function SeaWarKingHistoryView:refreshView(data)
	local tvData = data.hk or {}
	self.ui:setTableViewDataSource("m_tvKingList", tvData)
end

function SeaWarKingHistoryView:onEnter( ... )
	UIComponent:call("showPopupView", 1)
	gNotifierCenter:listen("MsgUpdateKingHistoryView", self.refreshView, self)
end

function SeaWarKingHistoryView:onExit( ... )
	gNotifierCenter:ignoreScope(self)
end

return SeaWarKingHistoryView