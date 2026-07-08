----------------------------
-- Author: Elex
-- Date: 2018-11-01 Thursday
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
local QuickEquipmentDetailTabCell_v2_ui = class("QuickEquipmentDetailTabCell_v2_ui")

--#ui propertys


--#function
function QuickEquipmentDetailTabCell_v2_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailTabCell_v2_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailTabCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentDetailTabCell_v2_ui:initLang()
end

function QuickEquipmentDetailTabCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailTabCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailTabCell_v2_ui:onTabClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClicked", pSender, event)
end

return QuickEquipmentDetailTabCell_v2_ui

