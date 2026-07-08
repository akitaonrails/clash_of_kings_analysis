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
local QuickEquipmentDetailMagicIconCell_v2020_ui = class("QuickEquipmentDetailMagicIconCell_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentDetailMagicIconCell_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailMagicIconCell_v2020_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailMagicIconCell_v2020.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentDetailMagicIconCell_v2020_ui:initLang()
end

function QuickEquipmentDetailMagicIconCell_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailMagicIconCell_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailMagicIconCell_v2020_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return QuickEquipmentDetailMagicIconCell_v2020_ui

