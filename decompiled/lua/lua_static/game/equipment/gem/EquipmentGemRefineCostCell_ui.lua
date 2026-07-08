----------------------------
-- Author: Elex
-- Date: 2022-01-10 Monday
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
local EquipmentGemRefineCostCell_ui = class("EquipmentGemRefineCostCell_ui")

--#ui propertys


--#function
function EquipmentGemRefineCostCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRefineCostCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(209, true)
	CustomUtility:LoadUi("EquipmentGemRefineCostCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemRefineCostCell_ui:initLang()
end

function EquipmentGemRefineCostCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRefineCostCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentGemRefineCostCell_ui

