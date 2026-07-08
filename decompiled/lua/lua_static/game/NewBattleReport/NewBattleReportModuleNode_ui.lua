----------------------------
-- Author: Elex
-- Date: 2026-06-25 Thursday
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
local NewBattleReportModuleNode_ui = class("NewBattleReportModuleNode_ui")

--#ui propertys


--#function
function NewBattleReportModuleNode_ui:create(owner, viewType, paramTable)
	local ret = NewBattleReportModuleNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NEW_BattleReport3_Module.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewBattleReportModuleNode_ui:initLang()
end

function NewBattleReportModuleNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewBattleReportModuleNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewBattleReportModuleNode_ui

