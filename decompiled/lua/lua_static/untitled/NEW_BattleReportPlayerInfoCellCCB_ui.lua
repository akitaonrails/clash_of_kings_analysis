----------------------------
-- Author: Elex
-- Date: 2025-11-18 Tuesday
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
local NEW_BattleReportPlayerInfoCellCCB_ui = class("NEW_BattleReportPlayerInfoCellCCB_ui")

--#ui propertys


--#function
function NEW_BattleReportPlayerInfoCellCCB_ui:create(owner, viewType, paramTable)
	local ret = NEW_BattleReportPlayerInfoCellCCB_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("NEW_BattleReportPlayerInfoCellCCB.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NEW_BattleReportPlayerInfoCellCCB_ui:initLang()
end

function NEW_BattleReportPlayerInfoCellCCB_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NEW_BattleReportPlayerInfoCellCCB_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NEW_BattleReportPlayerInfoCellCCB_ui:onBossPosClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBossPosClick", pSender, event)
end

return NEW_BattleReportPlayerInfoCellCCB_ui

