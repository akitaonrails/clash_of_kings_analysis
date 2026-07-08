----------------------------
-- Author: Elex
-- Date: 2021-07-30 Friday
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
local EquipmentGemEquipInfoView_v2021_ui = class("EquipmentGemEquipInfoView_v2021_ui")

--#ui propertys


--#function
function EquipmentGemEquipInfoView_v2021_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemEquipInfoView_v2021_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemEquipInfoView_v2021.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemEquipInfoView_v2021_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "350236")
	ButtonSmoker:setText(self.m_upgradeBtn, "5000030")
	ButtonSmoker:setText(self.m_recastBtn, "221037")
end

function EquipmentGemEquipInfoView_v2021_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemEquipInfoView_v2021_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemEquipInfoView_v2021_ui:onClickSuitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuitBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2021_ui:onClickUpgradeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgradeBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2021_ui:onRightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClick", pSender, event)
end

function EquipmentGemEquipInfoView_v2021_ui:onLeftBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftBtnClick", pSender, event)
end

function EquipmentGemEquipInfoView_v2021_ui:onClickRecastBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecastBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2021_ui:onClickDestroyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDestroyBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2021_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function EquipmentGemEquipInfoView_v2021_ui:onClickMateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMateBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2021_ui:onClickComposeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickComposeBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2021_ui:onClickDestroyConfirmBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDestroyConfirmBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2021_ui:onClickDestroyCancelBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDestroyCancelBtn", pSender, event)
end

function EquipmentGemEquipInfoView_v2021_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

return EquipmentGemEquipInfoView_v2021_ui

