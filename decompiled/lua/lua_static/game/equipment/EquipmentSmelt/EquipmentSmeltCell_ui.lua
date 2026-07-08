----------------------------
-- Author: Elex
-- Date: 2020-09-10 Thursday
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
local EquipmentSmeltCell_ui = class("EquipmentSmeltCell_ui")

--#ui propertys


--#function
function EquipmentSmeltCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentSmeltCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("EquipmentSmeltCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentSmeltCell_ui:initLang()
end

function EquipmentSmeltCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentSmeltCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentSmeltCell_ui

