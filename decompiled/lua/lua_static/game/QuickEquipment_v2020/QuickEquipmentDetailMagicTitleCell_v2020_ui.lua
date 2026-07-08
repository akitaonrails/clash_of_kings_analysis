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
local QuickEquipmentDetailMagicTitleCell_v2020_ui = class("QuickEquipmentDetailMagicTitleCell_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentDetailMagicTitleCell_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailMagicTitleCell_v2020_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("QuickEquipmentDetailMagicTitleCell_v2020.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentDetailMagicTitleCell_v2020_ui:initLang()
end

function QuickEquipmentDetailMagicTitleCell_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailMagicTitleCell_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailMagicTitleCell_v2020_ui:onTitleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTitleClick", pSender, event)
end

return QuickEquipmentDetailMagicTitleCell_v2020_ui

