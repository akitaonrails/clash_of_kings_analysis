----------------------------
-- Author: Elex
-- Date: 2024-09-04 Wednesday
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
local EquipmentGemDigNewView_ui = class("EquipmentGemDigNewView_ui")

--#ui propertys


--#function
function EquipmentGemDigNewView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemDigNewView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemDigNewView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemDigNewView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF110, "221292")
	LabelSmoker:setText(self.m_labelDigCount, "221262")
	LabelSmoker:setText(self.txt_check, "221263")
	LabelSmoker:setText(self.m_labelTitle, "221261")
	MarqueeSmoker:setText(self.m_labelRefind1, "52132219")
	MarqueeSmoker:setText(self.m_labelRefind2, "221261")
	MarqueeSmoker:setText(self.m_labelRefind, "52132211")
end

function EquipmentGemDigNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemDigNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemDigNewView_ui:onClickBtnRate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRate", pSender, event)
end

function EquipmentGemDigNewView_ui:onClickBtnInlay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInlay", pSender, event)
end

function EquipmentGemDigNewView_ui:onClickBtnUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUpgrade", pSender, event)
end

function EquipmentGemDigNewView_ui:onClickBtnRefine(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefine", pSender, event)
end

function EquipmentGemDigNewView_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function EquipmentGemDigNewView_ui:onClickBtnBuff(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuff", pSender, event)
end

function EquipmentGemDigNewView_ui:onClickBtnDig(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDig", pSender, event)
end

function EquipmentGemDigNewView_ui:onClickBtnAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdd", pSender, event)
end

function EquipmentGemDigNewView_ui:onClickBtnTen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTen", pSender, event)
end

function EquipmentGemDigNewView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function EquipmentGemDigNewView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return EquipmentGemDigNewView_ui

