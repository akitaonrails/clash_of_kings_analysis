----------------------------
-- Author: Elex
-- Date: 2020-09-03 Thursday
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
local EquipmentGemBuffTab2Cell_ui = class("EquipmentGemBuffTab2Cell_ui")

--#ui propertys


--#function
function EquipmentGemBuffTab2Cell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemBuffTab2Cell_ui.new()
	CustomUtility:LoadUi("EquipmentGemBuffTab2Cell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemBuffTab2Cell_ui:initLang()
end

function EquipmentGemBuffTab2Cell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemBuffTab2Cell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentGemBuffTab2Cell_ui

