----------------------------
-- Author: Elex
-- Date: 2020-08-27 Thursday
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
local EquipmentSmeltFilterNode_ui = class("EquipmentSmeltFilterNode_ui")

--#ui propertys


--#function
function EquipmentSmeltFilterNode_ui:create(owner, viewType, paramTable)
	local ret = EquipmentSmeltFilterNode_ui.new()
	CustomUtility:LoadUi("EquipmentSmeltFilterNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentSmeltFilterNode_ui:initLang()
	LabelSmoker:setText(self.m_lTitleLabel, "221054")
	LabelSmoker:setText(self.m_lLabel1, "119043")
	LabelSmoker:setText(self.m_lLabel2, "119044")
	LabelSmoker:setText(self.m_lLabel3, "119045")
	LabelSmoker:setText(self.m_lLabel4, "119046")
	LabelSmoker:setText(self.m_lLabel5, "119047")
	LabelSmoker:setText(self.m_lLabel6, "119048")
	LabelSmoker:setText(self.m_rTitleLabel, "221055")
	LabelSmoker:setText(self.m_rLabel1, "119014")
	LabelSmoker:setText(self.m_rLabel2, "119015")
	LabelSmoker:setText(self.m_rLabel3, "119016")
	LabelSmoker:setText(self.m_rLabel4, "119017")
	LabelSmoker:setText(self.m_rLabel5, "119018")
	LabelSmoker:setText(self.m_rLabel6, "119019")
	LabelSmoker:setText(self.m_allLabel, "102145")
	ButtonSmoker:setText(self.m_yesButton, "101274")
end

function EquipmentSmeltFilterNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentSmeltFilterNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentSmeltFilterNode_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onAllButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllButtonClick", pSender, event)
end

function EquipmentSmeltFilterNode_ui:onYesButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onYesButtonClick", pSender, event)
end

return EquipmentSmeltFilterNode_ui

