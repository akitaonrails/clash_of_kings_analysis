----------------------------
-- Author: Elex
-- Date: 2021-01-05 Tuesday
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
local NewEquipLabelCell_ui = class("NewEquipLabelCell_ui")

--#ui propertys


--#function
function NewEquipLabelCell_ui:create(owner, viewType, paramTable)
	local ret = NewEquipLabelCell_ui.new()
	CustomUtility:LoadUi("NewEquipLabelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewEquipLabelCell_ui:initLang()
end

function NewEquipLabelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipLabelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewEquipLabelCell_ui

