----------------------------
-- Author: Elex
-- Date: 2018-06-14 Thursday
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
local QuickEquipmentErrorCell_ui = class("QuickEquipmentErrorCell_ui")

--#ui propertys


--#function
function QuickEquipmentErrorCell_ui:create(owner, viewType)
	local ret = QuickEquipmentErrorCell_ui.new()
	CustomUtility:LoadUi("QuickEquipmentErrorCell.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentErrorCell_ui:initLang()
end

function QuickEquipmentErrorCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentErrorCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return QuickEquipmentErrorCell_ui

