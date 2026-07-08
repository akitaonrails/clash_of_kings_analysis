----------------------------
-- Author: Elex
-- Date: 2023-07-12 Wednesday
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
local QuickEquipmentMainCell_v2020_ui = class("QuickEquipmentMainCell_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentMainCell_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentMainCell_v2020_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("QuickEquipmentMainCell_v2020.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentMainCell_v2020_ui:initLang()
	ButtonSmoker:setText(self.m_configBtn, "550075")
	ButtonSmoker:setText(self.m_switchBtn, "550076")
end

function QuickEquipmentMainCell_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentMainCell_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentMainCell_v2020_ui:onClickBuyCol(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyCol", pSender, event)
end

function QuickEquipmentMainCell_v2020_ui:onClickConfig(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfig", pSender, event)
end

function QuickEquipmentMainCell_v2020_ui:onClickSwitch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSwitch", pSender, event)
end

return QuickEquipmentMainCell_v2020_ui

