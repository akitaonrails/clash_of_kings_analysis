----------------------------
-- Author: Elex
-- Date: 2024-12-05 Thursday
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
local OLegendBattleEffectView_ui = class("OLegendBattleEffectView_ui")

--#ui propertys


--#function
function OLegendBattleEffectView_ui:create(owner, viewType, paramTable)
	local ret = OLegendBattleEffectView_ui.new()
	CustomUtility:LoadUi("OLegendBattleEffectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendBattleEffectView_ui:initLang()
end

function OLegendBattleEffectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendBattleEffectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendBattleEffectView_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

return OLegendBattleEffectView_ui

