----------------------------
-- Author: Elex
-- Date: 2020-09-24 Thursday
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
local EquipmentGemInlayCell_ui = class("EquipmentGemInlayCell_ui")

--#ui propertys


--#function
function EquipmentGemInlayCell_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemInlayCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemInlayCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemInlayCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnChange, "221267")
	ButtonSmoker:setText(self.m_btnUp, "221266")
end

function EquipmentGemInlayCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemInlayCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemInlayCell_ui:onClickBtnTakeOff(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTakeOff", pSender, event)
end

function EquipmentGemInlayCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function EquipmentGemInlayCell_ui:onClickBtnChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnChange", pSender, event)
end

function EquipmentGemInlayCell_ui:onClickBtnUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUp", pSender, event)
end

return EquipmentGemInlayCell_ui

