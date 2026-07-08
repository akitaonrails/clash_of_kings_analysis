----------------------------
-- Author: Elex
-- Date: 2025-01-03 Friday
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
local OLegendBattleEvaluationView_ui = class("OLegendBattleEvaluationView_ui")

--#ui propertys


--#function
function OLegendBattleEvaluationView_ui:create(owner, viewType, paramTable)
	local ret = OLegendBattleEvaluationView_ui.new()
	CustomUtility:LoadUi("OLegendBattleEvaluationView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendBattleEvaluationView_ui:initLang()
end

function OLegendBattleEvaluationView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendBattleEvaluationView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendBattleEvaluationView_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

function OLegendBattleEvaluationView_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

return OLegendBattleEvaluationView_ui

