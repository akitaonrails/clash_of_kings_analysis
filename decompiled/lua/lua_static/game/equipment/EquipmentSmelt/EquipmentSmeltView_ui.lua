----------------------------
-- Author: Elex
-- Date: 2020-09-21 Monday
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
local EquipmentSmeltView_ui = class("EquipmentSmeltView_ui")

--#ui propertys


--#function
function EquipmentSmeltView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentSmeltView_ui.new()
	CustomUtility:DoRes(306, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("EquipmentSmeltView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentSmeltView_ui:initLang()
	LabelSmoker:setText(self.m_lTitleLabel, "115232")
	LabelSmoker:setText(self.m_lLabel1, "161026")
	LabelSmoker:setText(self.m_lLabel2, "10200317")
	LabelSmoker:setText(self.m_rTitleLabel, "221054")
	LabelSmoker:setText(self.m_rLabel1, "119043")
	LabelSmoker:setText(self.m_rLabel2, "119044")
	LabelSmoker:setText(self.m_rLabel3, "119045")
	LabelSmoker:setText(self.m_rLabel4, "119046")
	LabelSmoker:setText(self.m_rLabel5, "119047")
	LabelSmoker:setText(self.m_rLabel6, "119048")
	LabelSmoker:setText(self.m_allLabel, "102145")
	LabelSmoker:setText(self.m_descReward, "10200323")
	LabelSmoker:setText(self.m_titleLabel, "10200312")
	ButtonSmoker:setText(self.m_equiBtn, "119027")
	ButtonSmoker:setText(self.m_mateBtn, "119026")
	ButtonSmoker:setText(self.m_onekeyBtn, "102145")
	ButtonSmoker:setText(self.m_smeltBtn, "10200310")
	ButtonSmoker:setText(self.m_mergeBtn, "119028")
	ButtonSmoker:setText(self.m_yesButton, "101274")
end

function EquipmentSmeltView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentSmeltView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentSmeltView_ui:onClickEquiBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquiBtn", pSender, event)
end

function EquipmentSmeltView_ui:onClickMateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMateBtn", pSender, event)
end

function EquipmentSmeltView_ui:onClickHelpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelpBtn", pSender, event)
end

function EquipmentSmeltView_ui:onSelectBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectBtnClick", pSender, event)
end

function EquipmentSmeltView_ui:onClickOnekeyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOnekeyBtn", pSender, event)
end

function EquipmentSmeltView_ui:onClickSmeltBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSmeltBtn", pSender, event)
end

function EquipmentSmeltView_ui:onClickShopBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShopBtn", pSender, event)
end

function EquipmentSmeltView_ui:onClickMergeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMergeBtn", pSender, event)
end

function EquipmentSmeltView_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentSmeltView_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function EquipmentSmeltView_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentSmeltView_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentSmeltView_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentSmeltView_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentSmeltView_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentSmeltView_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function EquipmentSmeltView_ui:onAllButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllButtonClick", pSender, event)
end

function EquipmentSmeltView_ui:onYesButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onYesButtonClick", pSender, event)
end

return EquipmentSmeltView_ui

