----------------------------
-- Author: Elex
-- Date: 2023-08-25 Friday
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
local EquipmentRecastStateView_ui = class("EquipmentRecastStateView_ui")

--#ui propertys


--#function
function EquipmentRecastStateView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentRecastStateView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("EquipmentRecastStateView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentRecastStateView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "52620500")
	ButtonSmoker:setText(self.m_confirmBtn, "101274")
end

function EquipmentRecastStateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentRecastStateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentRecastStateView_ui:onConfirmBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmBtnClick", pSender, event)
end

return EquipmentRecastStateView_ui

