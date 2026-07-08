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
local QuickEquipmentDetailMagicCell_v2020_ui = class("QuickEquipmentDetailMagicCell_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentDetailMagicCell_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailMagicCell_v2020_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailMagicCell_v2020.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentDetailMagicCell_v2020_ui:initLang()
end

function QuickEquipmentDetailMagicCell_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailMagicCell_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailMagicCell_v2020_ui:onWearClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWearClick", pSender, event)
end

function QuickEquipmentDetailMagicCell_v2020_ui:onOffClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOffClick", pSender, event)
end

return QuickEquipmentDetailMagicCell_v2020_ui

