----------------------------
-- Author: Elex
-- Date: 2024-12-23 Monday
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
local OLegendUnlockConditionCell_ui = class("OLegendUnlockConditionCell_ui")

--#ui propertys


--#function
function OLegendUnlockConditionCell_ui:create(owner, viewType, paramTable)
	local ret = OLegendUnlockConditionCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("OLegendUnlockConditionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendUnlockConditionCell_ui:initLang()
	ButtonSmoker:setText(self.m_pControlGo, "164952")
end

function OLegendUnlockConditionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendUnlockConditionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendUnlockConditionCell_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return OLegendUnlockConditionCell_ui

