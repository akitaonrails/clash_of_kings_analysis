----------------------------
-- Author: Elex
-- Date: 2020-01-08 Wednesday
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
local CiviMiracleDefenceReportView_ui = class("CiviMiracleDefenceReportView_ui")

--#ui propertys


--#function
function CiviMiracleDefenceReportView_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceReportView_ui.new()
	CustomUtility:LoadUi("CiviMiracleDefenceReportView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CiviMiracleDefenceReportView_ui:initLang()
end

function CiviMiracleDefenceReportView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceReportView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleDefenceReportView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceReportCell", 1, 10, "CiviMiracleDefenceReportCell")
end

function CiviMiracleDefenceReportView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CiviMiracleDefenceReportView_ui

