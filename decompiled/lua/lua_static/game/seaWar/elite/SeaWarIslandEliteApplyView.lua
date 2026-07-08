-- 新海域 海岛精英申请View
local SeaWarIslandEliteApplyView = class( "SeaWarIslandEliteApplyView", function() return PopupBaseView:create() end)

function SeaWarIslandEliteApplyView:create()
	local view = SeaWarIslandEliteApplyView.new()
	Drequire("game.seaWar.elite.SeaWarIslandEliteApplyView_ui"):create(view, 1)
	view:initView()
	return view
end

function SeaWarIslandEliteApplyView:initView()
	self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
	self.swCtrl:reqCampApplyList()
end

function SeaWarIslandEliteApplyView:refreshView(data)
	local tvData = data.applyList or {}
	self.ui:setTableViewDataSource("m_tableView", tvData)
end

function SeaWarIslandEliteApplyView:onEnter()
	gNotifierCenter:listen("MsgUpdateSeaWarCampApplyList", self.refreshView, self)
end

function SeaWarIslandEliteApplyView:onExit()
	gNotifierCenter:ignoreScope(self)
end

return SeaWarIslandEliteApplyView