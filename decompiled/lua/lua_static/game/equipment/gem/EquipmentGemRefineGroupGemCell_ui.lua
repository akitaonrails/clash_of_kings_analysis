----------------------------
-- Author: Elex
-- Date: 2024-08-28 Wednesday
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
local EquipmentGemRefineGroupGemCell_ui = class("EquipmentGemRefineGroupGemCell_ui")

--#ui propertys


--#function
function EquipmentGemRefineGroupGemCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRefineGroupGemCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("EquipmentGemRefineGroupGemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemRefineGroupGemCell_ui:initLang()
end

function EquipmentGemRefineGroupGemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRefineGroupGemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentGemRefineGroupGemCell_ui

