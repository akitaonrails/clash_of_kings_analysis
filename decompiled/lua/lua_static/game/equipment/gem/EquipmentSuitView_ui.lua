----------------------------
-- Author: Elex
-- Date: 2024-07-31 Wednesday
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
local EquipmentSuitView_ui = class("EquipmentSuitView_ui")

--#ui propertys


--#function
function EquipmentSuitView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentSuitView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("EquipmentSuitView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentSuitView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "190001")
end

function EquipmentSuitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentSuitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentSuitView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function EquipmentSuitView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function EquipmentSuitView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

return EquipmentSuitView_ui

