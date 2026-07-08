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
local EquipmentRecastAutoCell_ui = class("EquipmentRecastAutoCell_ui")

--#ui propertys


--#function
function EquipmentRecastAutoCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentRecastAutoCell_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("EquipmentRecastAutoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentRecastAutoCell_ui:initLang()
	LabelSmoker:setText(self.m_title, "52620501")
	LabelSmoker:setText(self.m_random, "52620502")
end

function EquipmentRecastAutoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentRecastAutoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentRecastAutoCell_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

return EquipmentRecastAutoCell_ui

