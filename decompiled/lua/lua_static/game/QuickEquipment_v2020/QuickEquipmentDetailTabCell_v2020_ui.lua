----------------------------
-- Author: Elex
-- Date: 2020-12-03 Thursday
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
local QuickEquipmentDetailTabCell_v2020_ui = class("QuickEquipmentDetailTabCell_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentDetailTabCell_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailTabCell_v2020_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailTabCell_v2020.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentDetailTabCell_v2020_ui:initLang()
end

function QuickEquipmentDetailTabCell_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailTabCell_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return QuickEquipmentDetailTabCell_v2020_ui

