----------------------------
-- Author: Elex
-- Date: 2023-08-24 Thursday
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
local EquipmentRecastCell_ui = class("EquipmentRecastCell_ui")

--#ui propertys


--#function
function EquipmentRecastCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentRecastCell_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("EquipmentRecastCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentRecastCell_ui:initLang()
end

function EquipmentRecastCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentRecastCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentRecastCell_ui

