----------------------------
-- Author: Elex
-- Date: 2025-04-22 Tuesday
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
local EquipmentGemBonusViewNode_New_ui = class("EquipmentGemBonusViewNode_New_ui")

--#ui propertys


--#function
function EquipmentGemBonusViewNode_New_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemBonusViewNode_New_ui.new()
	CustomUtility:LoadUi("EquipmentGemBonusViewNode_New.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemBonusViewNode_New_ui:initLang()
end

function EquipmentGemBonusViewNode_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemBonusViewNode_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentGemBonusViewNode_New_ui

