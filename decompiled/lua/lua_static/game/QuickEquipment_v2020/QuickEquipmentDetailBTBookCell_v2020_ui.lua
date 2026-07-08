----------------------------
-- Author: Elex
-- Date: 2025-09-16 Tuesday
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
local QuickEquipmentDetailBTBookCell_v2020_ui = class("QuickEquipmentDetailBTBookCell_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentDetailBTBookCell_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailBTBookCell_v2020_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailBTBookCell_v2020.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentDetailBTBookCell_v2020_ui:initLang()
	ButtonSmoker:setText(self.m_setGuardBtn, "9700205")
	ButtonSmoker:setText(self.m_cancelGuardBtn, "108532")
end

function QuickEquipmentDetailBTBookCell_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailBTBookCell_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailBTBookCell_v2020_ui:onClickSetGuard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetGuard", pSender, event)
end

function QuickEquipmentDetailBTBookCell_v2020_ui:onClickCancelGuard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancelGuard", pSender, event)
end

return QuickEquipmentDetailBTBookCell_v2020_ui

