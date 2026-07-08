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
local EquipmentGemBonusViewCell_New_ui = class("EquipmentGemBonusViewCell_New_ui")

--#ui propertys


--#function
function EquipmentGemBonusViewCell_New_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemBonusViewCell_New_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemBonusViewCell_New.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemBonusViewCell_New_ui:initLang()
end

function EquipmentGemBonusViewCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemBonusViewCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentGemBonusViewCell_New_ui

