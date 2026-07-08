----------------------------
-- Author: Elex
-- Date: 2025-06-30 Monday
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
local ClashSettlementPreNode_ui = class("ClashSettlementPreNode_ui")

--#ui propertys


--#function
function ClashSettlementPreNode_ui:create(owner, viewType, paramTable)
	local ret = ClashSettlementPreNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("ClashSettlementPreNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ClashSettlementPreNode_ui:initLang()
	LabelSmoker:setText(self.m_lbState, "672852")
end

function ClashSettlementPreNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ClashSettlementPreNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ClashSettlementPreNode_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

return ClashSettlementPreNode_ui

