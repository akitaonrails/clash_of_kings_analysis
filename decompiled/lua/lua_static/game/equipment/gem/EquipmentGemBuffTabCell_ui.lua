----------------------------
-- Author: Elex
-- Date: 2020-11-24 Tuesday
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
local EquipmentGemBuffTabCell_ui = class("EquipmentGemBuffTabCell_ui")

--#ui propertys


--#function
function EquipmentGemBuffTabCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemBuffTabCell_ui.new()
	CustomUtility:LoadUi("EquipmentGemBuffTabCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemBuffTabCell_ui:initLang()
end

function EquipmentGemBuffTabCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemBuffTabCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EquipmentGemBuffTabCell_ui

