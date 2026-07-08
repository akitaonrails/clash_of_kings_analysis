----------------------------
-- Author: Elex
-- Date: 2017-08-22 18:23:17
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
local NewEquipListColorNumCell_ui = class("NewEquipListColorNumCell_ui")

--#ui propertys


--#function
function NewEquipListColorNumCell_ui:create(owner, viewType)
	local ret = NewEquipListColorNumCell_ui.new()
	CustomUtility:LoadUi("NewEquipListColorNumCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewEquipListColorNumCell_ui:initLang()
end

function NewEquipListColorNumCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipListColorNumCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewEquipListColorNumCell_ui

