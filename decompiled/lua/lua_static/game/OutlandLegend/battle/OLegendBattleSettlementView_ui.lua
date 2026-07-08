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
local OLegendBattleSettlementView_ui = class("OLegendBattleSettlementView_ui")

--#ui propertys


--#function
function OLegendBattleSettlementView_ui:create(owner, viewType, paramTable)
	local ret = OLegendBattleSettlementView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendBattleSettlementView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendBattleSettlementView_ui:initLang()
	ButtonSmoker:setText(self.m_pControlButton6, "101274")
	MarqueeSmoker:setText(self.m_pLabelTTF83, "52902683")
end

function OLegendBattleSettlementView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendBattleSettlementView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendBattleSettlementView_ui:onButtonOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonOK", pSender, event)
end

function OLegendBattleSettlementView_ui:onButtonLogs(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonLogs", pSender, event)
end

return OLegendBattleSettlementView_ui

