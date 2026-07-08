----------------------------
-- Author: Elex
-- Date: 2026-04-10 Friday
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
local EquipmentStrength2026CostCell_ui = class("EquipmentStrength2026CostCell_ui")

--#ui propertys


--#function
function EquipmentStrength2026CostCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentStrength2026CostCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("EquipmentStrength2026CostCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentStrength2026CostCell_ui:initLang()
end

function EquipmentStrength2026CostCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentStrength2026CostCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentStrength2026CostCell_ui:onClickAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdd", pSender, event)
end

return EquipmentStrength2026CostCell_ui

