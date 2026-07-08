----------------------------
-- Author: Elex
-- Date: 2021-04-19 Monday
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
local EquipmentGemDigView_ui = class("EquipmentGemDigView_ui")

--#ui propertys


--#function
function EquipmentGemDigView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemDigView_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(600, true)
	CustomUtility:LoadUi("EquipmentGemDigView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemDigView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF105, "221265")
	LabelSmoker:setText(self.m_pLabelTTF106, "221261")
	LabelSmoker:setText(self.m_pLabelTTF110, "221292")
	LabelSmoker:setText(self.m_pLabelTTF120, "221293")
	LabelSmoker:setText(self.m_pLabelTTF121, "221294")
	LabelSmoker:setText(self.m_pLabelTTF122, "221295")
	LabelSmoker:setText(self.m_pLabelTTF123, "221296")
	LabelSmoker:setText(self.m_pLabelTTF124, "221297")
	LabelSmoker:setText(self.m_labelProcess, "221264")
	LabelSmoker:setText(self.m_labelDigCount, "221262")
	LabelSmoker:setText(self.txt_check, "221263")
	LabelSmoker:setText(self.m_labelTitle, "221261")
	ButtonSmoker:setText(self.m_btnMore, "102162")
	ButtonSmoker:setText(self.m_btnDig, "221290")
	MarqueeSmoker:setText(self.m_labelRefind, "52132211")
end

function EquipmentGemDigView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemDigView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemDigView_ui:onClickBtnMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMore", pSender, event)
end

function EquipmentGemDigView_ui:onControlButton109(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton109", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnInlay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInlay", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUpgrade", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnRare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRare", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnBox1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBox1", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnBox2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBox2", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnBox3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBox3", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnRefine(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefine", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnBuff(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuff", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnDig(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDig", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnRate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRate", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdd", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnTen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTen", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function EquipmentGemDigView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return EquipmentGemDigView_ui

