----------------------------
-- Author: Elex
-- Date: 2017-10-16 Monday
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
local NewEquipListColorCell_ui = class("NewEquipListColorCell_ui")

--#ui propertys


--#function
function NewEquipListColorCell_ui:create(owner, viewType)
	local ret = NewEquipListColorCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("NewEquipListColorCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewEquipListColorCell_ui:initLang()
end

function NewEquipListColorCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipListColorCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewEquipListColorCell_ui:onColorBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onColorBtnClick", pSender, event)
end

return NewEquipListColorCell_ui

