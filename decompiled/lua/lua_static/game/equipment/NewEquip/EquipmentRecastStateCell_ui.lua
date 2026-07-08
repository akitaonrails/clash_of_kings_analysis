----------------------------
-- Author: Elex
-- Date: 2023-08-25 Friday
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
local EquipmentRecastStateCell_ui = class("EquipmentRecastStateCell_ui")

--#ui propertys


--#function
function EquipmentRecastStateCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentRecastStateCell_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("EquipmentRecastStateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentRecastStateCell_ui:initLang()
	LabelSmoker:setText(self.m_random, "52620502")
end

function EquipmentRecastStateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentRecastStateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentRecastStateCell_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

return EquipmentRecastStateCell_ui

