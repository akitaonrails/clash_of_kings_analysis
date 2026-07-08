-- 联盟对决所有场次界面
local AllianceDuelBattlesView = class("AllianceDuelBattlesView",
	function()
		return PopupBaseView:create()
	end
)

AllianceDuelBattlesView.__index = AllianceDuelBattlesView

function AllianceDuelBattlesView:create(st, showType)
	local view = AllianceDuelBattlesView.new()
	Drequire("game.AllianceDuel.AllianceDuelBattlesView_ui"):create(view, 0)
	if view:initView(st, showType) then
		return view
	else
		return nil
	end
end

function AllianceDuelBattlesView:initView(st, showType)
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self.st = st
	self.m_showType = showType or 0  -- 战报0或者视频1
	local titleStr = {"623936", "624066"}
	self.ui.m_titleTxt:setString(getLang(titleStr[self.m_showType+1]))
	self:sendCmdGetData()
	return true
end

function AllianceDuelBattlesView:sendCmdGetData()
	self.adCtrl:requestData(self.adCtrl:getMsgStr("history"))
end

function AllianceDuelBattlesView:refreshData(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "AllianceDuelBattlesView:refreshData", 10)
	local sourceData, winTimes = self.adCtrl:getAllBattleResultData(tbl, self.st)
	for k=1, #sourceData do
		sourceData[k].showType = self.m_showType
	end
	self.ui:setTableViewDataSource("m_listTableView", sourceData)
end

function AllianceDuelBattlesView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.refreshData, "MsgAllianceDuelBattleHistoryCommand")
end

function AllianceDuelBattlesView:onExit()
	unregisterScriptObserver(self, "MsgAllianceDuelBattleHistoryCommand")
end

function AllianceDuelBattlesView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return AllianceDuelBattlesView
