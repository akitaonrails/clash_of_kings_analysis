----------------------------
-- Author: Elex
-- Date: 2024-07-31 Wednesday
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
local EquipmentGemBonusViewNode_ui = class("EquipmentGemBonusViewNode_ui")

--#ui propertys


--#function
function EquipmentGemBonusViewNode_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemBonusViewNode_ui.new()
	CustomUtility:LoadUi("EquipmentGemBonusViewNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemBonusViewNode_ui:initLang()
end

function EquipmentGemBonusViewNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemBonusViewNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentGemBonusViewNode_ui

