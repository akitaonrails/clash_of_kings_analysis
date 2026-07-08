----------------------------
-- Author: Elex
-- Date: 2023-07-05 Wednesday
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
local QuickEquipmentDetailDragonCell_v2020_double_ui = class("QuickEquipmentDetailDragonCell_v2020_double_ui")

--#ui propertys


--#function
function QuickEquipmentDetailDragonCell_v2020_double_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailDragonCell_v2020_double_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailDragonCell_v2020_double.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentDetailDragonCell_v2020_double_ui:initLang()
end

function QuickEquipmentDetailDragonCell_v2020_double_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailDragonCell_v2020_double_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailDragonCell_v2020_double_ui:onButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClick", pSender, event)
end

function QuickEquipmentDetailDragonCell_v2020_double_ui:onButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClick", pSender, event)
end

function QuickEquipmentDetailDragonCell_v2020_double_ui:onActiveGarrisonBuildingClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onActiveGarrisonBuildingClick", pSender, event)
end

return QuickEquipmentDetailDragonCell_v2020_double_ui

