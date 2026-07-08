----------------------------
-- Author: Elex
-- Date: 2021-01-19 Tuesday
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
local EquipmentGemChangeCell_ui = class("EquipmentGemChangeCell_ui")

--#ui propertys


--#function
function EquipmentGemChangeCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemChangeCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("EquipmentGemChangeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemChangeCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF10, "115837")
	LabelSmoker:setText(self.m_labelHint, "52034869")
	ButtonSmoker:setText(self.m_btn, "221267")
end

function EquipmentGemChangeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemChangeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemChangeCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return EquipmentGemChangeCell_ui

