----------------------------
-- Author: Elex
-- Date: 2024-12-30 Monday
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
local OLegendBattleEffectCell_ui = class("OLegendBattleEffectCell_ui")

--#ui propertys


--#function
function OLegendBattleEffectCell_ui:create(owner, viewType, paramTable)
	local ret = OLegendBattleEffectCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendBattleEffectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendBattleEffectCell_ui:initLang()
end

function OLegendBattleEffectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendBattleEffectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OLegendBattleEffectCell_ui

