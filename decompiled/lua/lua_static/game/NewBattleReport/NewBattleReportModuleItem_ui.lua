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
local NewBattleReportModuleItem_ui = class("NewBattleReportModuleItem_ui")

--#ui propertys


--#function
function NewBattleReportModuleItem_ui:create(owner, viewType, paramTable)
	local ret = NewBattleReportModuleItem_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(999, true)
	CustomUtility:LoadUi("NEW_BattleReport3_ModuleItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewBattleReportModuleItem_ui:initLang()
end

function NewBattleReportModuleItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewBattleReportModuleItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewBattleReportModuleItem_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return NewBattleReportModuleItem_ui

