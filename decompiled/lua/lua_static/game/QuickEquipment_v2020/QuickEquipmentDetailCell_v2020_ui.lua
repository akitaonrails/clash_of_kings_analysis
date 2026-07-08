----------------------------
-- Author: Elex
-- Date: 2020-11-27 Friday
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
local QuickEquipmentDetailCell_v2020_ui = class("QuickEquipmentDetailCell_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentDetailCell_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailCell_v2020_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailCell_v2020.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentDetailCell_v2020_ui:initLang()
end

function QuickEquipmentDetailCell_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailCell_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailCell_v2020_ui:onClickGet_1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_1", pSender, event)
end

function QuickEquipmentDetailCell_v2020_ui:onClickGet_2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_2", pSender, event)
end

function QuickEquipmentDetailCell_v2020_ui:onClickGet_3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_3", pSender, event)
end

function QuickEquipmentDetailCell_v2020_ui:onClickGet_4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet_4", pSender, event)
end

return QuickEquipmentDetailCell_v2020_ui

