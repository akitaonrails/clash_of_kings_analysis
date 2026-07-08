-- 联盟对决战报界面
local AllianceDuelReportListView = class("AllianceDuelReportListView",
	function()
		return PopupBaseView:create()
	end
)

AllianceDuelReportListView.__index = AllianceDuelReportListView

function AllianceDuelReportListView:create(params)
	local view = AllianceDuelReportListView.new()
	Drequire("game.AllianceDuel.AllianceDuelReportListView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function AllianceDuelReportListView:initView(params)
	self.adCtrl = require("game.AllianceDuel.AllianceDuelController").getInstance()
	self.st = params.st
	self.round = params.round
	self.m_tab = 0
	self:sendCmdGetData()
	return true
end

function AllianceDuelReportListView:sendCmdGetData()
	self.adCtrl:requestData(self.adCtrl:getMsgStr("record"), self.round)
end

function AllianceDuelReportListView:onBtnLeft()
	self:setViewByTab(1)
end

function AllianceDuelReportListView:onBtnCenter()
	self:setViewByTab(2)
end

function AllianceDuelReportListView:onBtnRight()
	self:setViewByTab(3)
end

function AllianceDuelReportListView:setViewByTab(tab)
	if self.m_tab == tab then
		return
	end

	self.m_tab = tab
	self.ui.m_btnLeft:setEnabled(self.m_tab ~= 1)
	self.ui.m_btnCenter:setEnabled(self.m_tab ~= 2)
	self.ui.m_btnRight:setEnabled(self.m_tab ~= 3)

	local sourceData = self.m_sourceData["tab" .. self.m_tab]
	table.sort(sourceData,function ( a,b )
		return tonumber(a.m_st) < tonumber(b.m_st)
	end)

	self.ui:setTableViewDataSource("m_listTableView", sourceData)
end

function AllianceDuelReportListView:refreshData(params)
	local tbl = dictToLuaTable(params)
	dump(tbl, "AllianceDuelReportListView:refreshData", 10)
	self:analysisData(tbl)
	self:onBtnLeft()
end

function AllianceDuelReportListView:analysisData(tbl)
	self.m_sourceData = {tab1={}, tab2={}, tab3= {}}
	self.mySide = tbl.myside or 0
	local fight = utils.jsonDecode(tbl.fight) or {}
	for k, v in pairs(fight) do
		local data = v 
		local attUserData = self:getDataByUid(v.atk, tbl.beginAry)
		local defUserData = self:getDataByUid(v.def, tbl.beginAry)
		data["userData"] = {}
		table.insert( data["userData"], #data["userData"] + 1, attUserData )
		table.insert( data["userData"], #data["userData"] + 1, defUserData )
		v.mySide = self.mySide
		if data.m_st <= self.st or self.st == -1 then
			table.insert( self.m_sourceData["tab" .. (tonumber(v.row) + 1)], #self.m_sourceData["tab" .. (tonumber(v.row) + 1)] + 1, v )
		end
	end

	-- dump(self.m_sourceData, "AllianceDuelReportListView:analysisData", 10)
end

function AllianceDuelReportListView:getDataByUid(uid, beginAry)
	local userData = {}
	for i=1, #beginAry do
		local v = beginAry[i]
		if v.uid == uid and v.name and v.name ~="" then
			local jsonTbl = utils.jsonDecode(v.name)
			userData = jsonTbl
		end
	end
	return userData
end

function AllianceDuelReportListView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.refreshData, "MsgAllianceDuelRecordCommand")
end

function AllianceDuelReportListView:onExit()
	unregisterScriptObserver(self, "MsgAllianceDuelRecordCommand")
end

function AllianceDuelReportListView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return AllianceDuelReportListView
