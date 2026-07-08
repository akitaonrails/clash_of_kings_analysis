----------------------------
-- Author: Elex
-- Date: 2024-04-02 Tuesday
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
local PVEBuildTreatView_ui = class("PVEBuildTreatView_ui")

--#ui propertys


--#function
function PVEBuildTreatView_ui:create(owner, viewType, paramTable)
	local ret = PVEBuildTreatView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEBuildTreatView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PVEBuildTreatView_ui:initLang()
end

function PVEBuildTreatView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBuildTreatView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBuildTreatView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function PVEBuildTreatView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function PVEBuildTreatView_ui:onClickHeal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeal", pSender, event)
end

function PVEBuildTreatView_ui:onConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirm", pSender, event)
end

function PVEBuildTreatView_ui:onCancelHeal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelHeal", pSender, event)
end

function PVEBuildTreatView_ui:initTableView()
	TableViewSmoker:createView(self, "m_headList", "game.PVE2023.PVETeamCell", 0, 10, "PVETeamCell")
end

function PVEBuildTreatView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PVEBuildTreatView_ui

