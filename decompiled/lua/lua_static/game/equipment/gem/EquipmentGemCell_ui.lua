----------------------------
-- Author: Elex
-- Date: 2023-08-11 Friday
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
local EquipmentGemCell_ui = class("EquipmentGemCell_ui")

--#ui propertys


--#function
function EquipmentGemCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("EquipmentGemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF10, "115837")
	LabelSmoker:setText(self.m_pLabelTTF11, "115837")
	LabelSmoker:setText(self.m_pLabelTTF12, "115837")
	LabelSmoker:setText(self.m_pLabelTTF13, "115837")
end

function EquipmentGemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemCell_ui:onClickBtnLock1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock1", pSender, event)
end

function EquipmentGemCell_ui:onClickBtnLock2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock2", pSender, event)
end

function EquipmentGemCell_ui:onClickBtnLock3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock3", pSender, event)
end

function EquipmentGemCell_ui:onClickBtnLock4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock4", pSender, event)
end

return EquipmentGemCell_ui

