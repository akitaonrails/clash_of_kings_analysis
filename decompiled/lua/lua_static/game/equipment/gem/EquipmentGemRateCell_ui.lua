----------------------------
-- Author: Elex
-- Date: 2021-03-22 Monday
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
local EquipmentGemRateCell_ui = class("EquipmentGemRateCell_ui")

--#ui propertys


--#function
function EquipmentGemRateCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRateCell_ui.new()
	CustomUtility:LoadUi("EquipmentGemRateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemRateCell_ui:initLang()
end

function EquipmentGemRateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentGemRateCell_ui

