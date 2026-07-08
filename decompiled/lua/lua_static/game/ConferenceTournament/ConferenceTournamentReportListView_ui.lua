----------------------------
-- Author: Elex
-- Date: 2021-08-19 Thursday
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
local ConferenceTournamentReportListView_ui = class("ConferenceTournamentReportListView_ui")

--#ui propertys


--#function
function ConferenceTournamentReportListView_ui:create(owner, viewType, paramTable)
	local ret = ConferenceTournamentReportListView_ui.new()
	CustomUtility:LoadUi("ConferenceTournamentReportListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ConferenceTournamentReportListView_ui:initLang()
	LabelSmoker:setText(self.m_lblChoose, "52248389")
	LabelSmoker:setText(self.m_lblName, "52248395")
	LabelSmoker:setText(self.m_titleTxt, "623936")
end

function ConferenceTournamentReportListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConferenceTournamentReportListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ConferenceTournamentReportListView_ui:onClickChoose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose", pSender, event)
end

function ConferenceTournamentReportListView_ui:onClickBlank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlank", pSender, event)
end

function ConferenceTournamentReportListView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function ConferenceTournamentReportListView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function ConferenceTournamentReportListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.ConferenceTournament.ConferenceTournamentReportListCell", 1, 5, "ConferenceTournamentReportListCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.ConferenceTournament.ConferenceTournamentSearchReportCell", 1, 5, "ConferenceTournamentSearchReportCell")
end

function ConferenceTournamentReportListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ConferenceTournamentReportListView_ui

