----------------------------
-- Author: Elex
-- Date: 2020-11-26 Thursday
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
local QuickEquipmentDetailFormationView_v2020_ui = class("QuickEquipmentDetailFormationView_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentDetailFormationView_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailFormationView_v2020_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailFormationView_v2020.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentDetailFormationView_v2020_ui:initLang()
end

function QuickEquipmentDetailFormationView_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailFormationView_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return QuickEquipmentDetailFormationView_v2020_ui

