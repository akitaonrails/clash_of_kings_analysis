----------------------------
-- Author: Elex
-- Date: 2020-05-27 Wednesday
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
local CiviMiracleDefenceMarchDetailView_ui = class("CiviMiracleDefenceMarchDetailView_ui")

--#ui propertys


--#function
function CiviMiracleDefenceMarchDetailView_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceMarchDetailView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CiviMiracleDefenceMarchDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CiviMiracleDefenceMarchDetailView_ui:initLang()
	LabelSmoker:setText(self.m_defenceValue1, "165040")
	LabelSmoker:setText(self.m_defenceValue2, "182121")
	LabelSmoker:setText(self.m_pLabelTTF21, "150215")
end

function CiviMiracleDefenceMarchDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceMarchDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleDefenceMarchDetailView_ui:onClickFlod(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFlod", pSender, event)
end

function CiviMiracleDefenceMarchDetailView_ui:onClickReportBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReportBtn", pSender, event)
end

function CiviMiracleDefenceMarchDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceMarchCell", 1, 10, "CiviMiracleDefenceMarchCell")
end

function CiviMiracleDefenceMarchDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CiviMiracleDefenceMarchDetailView_ui

