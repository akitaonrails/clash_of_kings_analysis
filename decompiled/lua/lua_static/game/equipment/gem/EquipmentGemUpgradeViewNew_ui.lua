----------------------------
-- Author: Elex
-- Date: 2025-10-28 Tuesday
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
local EquipmentGemUpgradeViewNew_ui = class("EquipmentGemUpgradeViewNew_ui")

--#ui propertys


--#function
function EquipmentGemUpgradeViewNew_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemUpgradeViewNew_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemUpgradeViewNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemUpgradeViewNew_ui:initLang()
	LabelSmoker:setText(self.m_pLabelLevelMax, "169843")
end

function EquipmentGemUpgradeViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemUpgradeViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemUpgradeViewNew_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function EquipmentGemUpgradeViewNew_ui:onUpdateClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpdateClick", pSender, event)
end

function EquipmentGemUpgradeViewNew_ui:onClickAddBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddBtn", pSender, event)
end

return EquipmentGemUpgradeViewNew_ui

