----------------------------
-- Author: Elex
-- Date: 2025-10-28 Tuesday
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
local EquipmentStrengthView_ui = class("EquipmentStrengthView_ui")

--#ui propertys


--#function
function EquipmentStrengthView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentStrengthView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("EquipmentStrengthView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentStrengthView_ui:initLang()
	LabelSmoker:setText(self.m_nowAddLabel, "350117")
	LabelSmoker:setText(self.m_nextAddLabel, "350117")
end

function EquipmentStrengthView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentStrengthView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentStrengthView_ui:onClickLevelUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLevelUp", pSender, event)
end

function EquipmentStrengthView_ui:onAddResBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddResBtnClick", pSender, event)
end

return EquipmentStrengthView_ui

