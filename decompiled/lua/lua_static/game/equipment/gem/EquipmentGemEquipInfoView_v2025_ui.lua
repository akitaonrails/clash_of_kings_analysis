----------------------------
-- Author: Elex
-- Date: 2025-07-29 Tuesday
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
local EquipmentGemEquipInfoView_v2025_ui = class("EquipmentGemEquipInfoView_v2025_ui")

--#ui propertys


--#function
function EquipmentGemEquipInfoView_v2025_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemEquipInfoView_v2025_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemEquipInfoView_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemEquipInfoView_v2025_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF12, "5000030 ")
	LabelSmoker:setText(self.m_msg1Label, "121987")
	LabelSmoker:setText(self.m_labelTitle1, "119056")
	LabelSmoker:setText(self.m_labelTitle2, "52376246")
	LabelSmoker:setText(self.m_labelTitle3, "52376247")
	LabelSmoker:setText(self.m_labelTitle4, "52376248")
	LabelSmoker:setText(self.m_labelTitle5, "52376249")
	ButtonSmoker:setText(self.m_destroyBtn, "119052")
	ButtonSmoker:setText(self.m_composeBtn, "119028")
	ButtonSmoker:setText(self.m_destroyConfirmBtn, "111683")
	ButtonSmoker:setText(self.m_destroyCancelBtn, "cancel_btn_label")
end

function EquipmentGemEquipInfoView_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemEquipInfoView_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemEquipInfoView_v2025_ui:onClickSuitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuitBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2025_ui:onRightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClick", pSender, event)
end

function EquipmentGemEquipInfoView_v2025_ui:onLeftBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftBtnClick", pSender, event)
end

function EquipmentGemEquipInfoView_v2025_ui:onClickUpgradeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgradeBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2025_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function EquipmentGemEquipInfoView_v2025_ui:onClickChangeTag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChangeTag", pSender, event)
end

function EquipmentGemEquipInfoView_v2025_ui:onClickDestroyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDestroyBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2025_ui:onClickMateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMateBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2025_ui:onClickComposeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickComposeBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2025_ui:onClickDestroyConfirmBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDestroyConfirmBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2025_ui:onClickDestroyCancelBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDestroyCancelBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2025_ui:onClickRecastBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecastBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2025_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return EquipmentGemEquipInfoView_v2025_ui

