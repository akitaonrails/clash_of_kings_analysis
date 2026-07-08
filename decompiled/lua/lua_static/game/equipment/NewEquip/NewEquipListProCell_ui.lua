----------------------------
-- Author: Elex
-- Date: 2022-05-25 Wednesday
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
local NewEquipListProCell_ui = class("NewEquipListProCell_ui")

--#ui propertys


--#function
function NewEquipListProCell_ui:create(owner, viewType, paramTable)
	local ret = NewEquipListProCell_ui.new()
	CustomUtility:LoadUi("NewEquipListProCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewEquipListProCell_ui:initLang()
end

function NewEquipListProCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipListProCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewEquipListProCell_ui

