----------------------------
-- Author: Elex
-- Date: 2024-08-26 Monday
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
local EquipmentGemRefineResultDialog_ui = class("EquipmentGemRefineResultDialog_ui")

--#ui propertys


--#function
function EquipmentGemRefineResultDialog_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRefineResultDialog_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemRefineResultDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemRefineResultDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "350405")
	LabelSmoker:setText(self.m_pLabelTTF18, "111661")
	LabelSmoker:setText(self.m_labelItemName1, "350405")
	LabelSmoker:setText(self.m_labelItemName2, "350405")
	ButtonSmoker:setText(self.m_btn, "110031")
end

function EquipmentGemRefineResultDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRefineResultDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemRefineResultDialog_ui:onClickBtnShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnShare", pSender, event)
end

function EquipmentGemRefineResultDialog_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return EquipmentGemRefineResultDialog_ui

