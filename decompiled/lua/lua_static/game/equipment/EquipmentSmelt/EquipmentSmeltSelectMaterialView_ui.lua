----------------------------
-- Author: Elex
-- Date: 2025-02-19 Wednesday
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
local EquipmentSmeltSelectMaterialView_ui = class("EquipmentSmeltSelectMaterialView_ui")

--#ui propertys


--#function
function EquipmentSmeltSelectMaterialView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentSmeltSelectMaterialView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("EquipmentSmeltSelectMaterialView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentSmeltSelectMaterialView_ui:initLang()
	ButtonSmoker:setText(self.m_useBtn, "10200310")
	ButtonSmoker:setText(self.m_btnCancel, "cancel_btn_label")
end

function EquipmentSmeltSelectMaterialView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentSmeltSelectMaterialView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentSmeltSelectMaterialView_ui:onClickBtnMax(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMax", pSender, event)
end

function EquipmentSmeltSelectMaterialView_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function EquipmentSmeltSelectMaterialView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function EquipmentSmeltSelectMaterialView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function EquipmentSmeltSelectMaterialView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return EquipmentSmeltSelectMaterialView_ui

