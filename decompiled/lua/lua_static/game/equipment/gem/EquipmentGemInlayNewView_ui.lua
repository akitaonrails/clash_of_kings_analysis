----------------------------
-- Author: Elex
-- Date: 2024-09-03 Tuesday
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
local EquipmentGemInlayNewView_ui = class("EquipmentGemInlayNewView_ui")

--#ui propertys


--#function
function EquipmentGemInlayNewView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemInlayNewView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemInlayNewView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemInlayNewView_ui:initLang()
	LabelSmoker:setText(self.m_lbNoGems, "52660721")
	LabelSmoker:setText(self.m_pLabelTTF118, "52660701")
	LabelSmoker:setText(self.m_pLabelTTF116, "52660702")
	ButtonSmoker:setText(self.m_btnHideInlayNode, "108572")
	ButtonSmoker:setText(self.m_inlayBtn, "221265")
	ButtonSmoker:setText(self.m_dischargeBtn, "119003")
end

function EquipmentGemInlayNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemInlayNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemInlayNewView_ui:onClickEquipment1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipment1", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickEquipment2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipment2", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickEquipment3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipment3", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickEquipment4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipment4", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickEquipment5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipment5", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickEquipment6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipment6", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickGemBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGemBtn1", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickGemBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGemBtn2", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickGemBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGemBtn3", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickBtnUp1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUp1", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickGemBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGemBtn1", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickBtnUp2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUp2", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickGemBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGemBtn2", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickGemBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGemBtn3", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickBtnUp3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnUp3", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickBtnSuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSuit", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickDischarge333(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDischarge333", pSender, event)
end

function EquipmentGemInlayNewView_ui:onCloseInlayNode(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseInlayNode", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickInlay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInlay", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickDischarge(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDischarge", pSender, event)
end

function EquipmentGemInlayNewView_ui:onClickBtnGemFilter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemFilter", pSender, event)
end

return EquipmentGemInlayNewView_ui

