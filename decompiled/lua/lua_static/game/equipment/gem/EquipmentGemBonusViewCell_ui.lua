----------------------------
-- Author: Elex
-- Date: 2024-08-27 Tuesday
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
local EquipmentGemBonusViewCell_ui = class("EquipmentGemBonusViewCell_ui")

--#ui propertys


--#function
function EquipmentGemBonusViewCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemBonusViewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemBonusViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemBonusViewCell_ui:initLang()
end

function EquipmentGemBonusViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemBonusViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentGemBonusViewCell_ui

