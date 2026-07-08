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
local QuickEquipmentDetailFormationCell_v2020_ui = class("QuickEquipmentDetailFormationCell_v2020_ui")

--#ui propertys


--#function
function QuickEquipmentDetailFormationCell_v2020_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailFormationCell_v2020_ui.new()
	CustomUtility:LoadUi("QuickEquipmentDetailFormationCell_v2020.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickEquipmentDetailFormationCell_v2020_ui:initLang()
	ButtonSmoker:setText(self.m_setGuardBtn, "9700205")
	ButtonSmoker:setText(self.m_cancelGuardBtn, "108532")
end

function QuickEquipmentDetailFormationCell_v2020_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailFormationCell_v2020_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailFormationCell_v2020_ui:onClickSetGuard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetGuard", pSender, event)
end

function QuickEquipmentDetailFormationCell_v2020_ui:onClickCancelGuard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancelGuard", pSender, event)
end

return QuickEquipmentDetailFormationCell_v2020_ui

