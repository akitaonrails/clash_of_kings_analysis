----------------------------
-- Author: Elex
-- Date: 2026-06-05 Friday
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
local NewBattleReportEquipment_ui = class("NewBattleReportEquipment_ui")

--#ui propertys


--#function
function NewBattleReportEquipment_ui:create(owner, viewType, paramTable)
	local ret = NewBattleReportEquipment_ui.new()
	CustomUtility:LoadUi("NEW_BattleReport3_Equipment.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewBattleReportEquipment_ui:initLang()
end

function NewBattleReportEquipment_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewBattleReportEquipment_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewBattleReportEquipment_ui:onClickEquipment(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipment", pSender, event)
end

return NewBattleReportEquipment_ui

