----------------------------
-- Author: Elex
-- Date: 2019-12-12 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local AllianceDuelReportListView_ui = class("AllianceDuelReportListView_ui")

--#ui propertys


--#function
function AllianceDuelReportListView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelReportListView_ui.new()
	CustomUtility:LoadUi("AllianceDuelReportListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceDuelReportListView_ui:initLang()
	LabelSmoker:setText(self.m_lblLeft, "623961")
	LabelSmoker:setText(self.m_lblOrganize, "623962")
	LabelSmoker:setText(self.m_lblRight, "623963")
	LabelSmoker:setText(self.m_titleTxt, "623936")
end

function AllianceDuelReportListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelReportListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelReportListView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function AllianceDuelReportListView_ui:onBtnCenter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnCenter", pSender, event)
end

function AllianceDuelReportListView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function AllianceDuelReportListView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AllianceDuelReportListView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceDuelReportListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceDuel.AllianceDuelReportListCell", 1, 5, "AllianceDuelReportListCell")
end

function AllianceDuelReportListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceDuelReportListView_ui

