----------------------------
-- Author: Elex
-- Date: 2020-08-06 Thursday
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
local QuickEquipmentMainCell_v2_ui = class("QuickEquipmentMainCell_v2_ui")

--#ui propertys


--#function
function QuickEquipmentMainCell_v2_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentMainCell_v2_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("QuickEquipmentMainCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentMainCell_v2_ui:initLang()
	ButtonSmoker:setText(self.m_configBtn, "550075")
	ButtonSmoker:setText(self.m_switchBtn, "550076")
end

function QuickEquipmentMainCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentMainCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentMainCell_v2_ui:onClickBuyCol(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyCol", pSender, event)
end

function QuickEquipmentMainCell_v2_ui:onClickConfig(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfig", pSender, event)
end

function QuickEquipmentMainCell_v2_ui:onClickSwitch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSwitch", pSender, event)
end

return QuickEquipmentMainCell_v2_ui

