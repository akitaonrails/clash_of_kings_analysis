----------------------------
-- Author: Elex
-- Date: 2024-08-21 Wednesday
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
local EquipmentGemRateNewCell_ui = class("EquipmentGemRateNewCell_ui")

--#ui propertys


--#function
function EquipmentGemRateNewCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRateNewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemRateNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemRateNewCell_ui:initLang()
end

function EquipmentGemRateNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRateNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentGemRateNewCell_ui

