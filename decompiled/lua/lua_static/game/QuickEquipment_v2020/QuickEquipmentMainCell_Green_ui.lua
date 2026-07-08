----------------------------
-- Author: Elex
-- Date: 2025-06-10 Tuesday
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
local QuickEquipmentMainCell_Green_ui = class("QuickEquipmentMainCell_Green_ui")

--#ui propertys


--#function
function QuickEquipmentMainCell_Green_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentMainCell_Green_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("QuickEquipmentMainCell_Green.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentMainCell_Green_ui:initLang()
	ButtonSmoker:setText(self.m_configBtn, "550075")
	ButtonSmoker:setText(self.m_switchBtn, "550076")
end

function QuickEquipmentMainCell_Green_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentMainCell_Green_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentMainCell_Green_ui:onClickBuyCol(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyCol", pSender, event)
end

function QuickEquipmentMainCell_Green_ui:onCancelActiveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelActiveClick", pSender, event)
end

function QuickEquipmentMainCell_Green_ui:onCancelActiveBuildClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelActiveBuildClick", pSender, event)
end

function QuickEquipmentMainCell_Green_ui:onClickConfig(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfig", pSender, event)
end

function QuickEquipmentMainCell_Green_ui:onClickSwitch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSwitch", pSender, event)
end

return QuickEquipmentMainCell_Green_ui

