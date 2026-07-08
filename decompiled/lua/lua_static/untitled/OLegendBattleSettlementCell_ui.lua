----------------------------
-- Author: Elex
-- Date: 2025-01-08 Wednesday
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
local OLegendBattleSettlementCell_ui = class("OLegendBattleSettlementCell_ui")

--#ui propertys


--#function
function OLegendBattleSettlementCell_ui:create(owner, viewType, paramTable)
	local ret = OLegendBattleSettlementCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendBattleSettlementCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendBattleSettlementCell_ui:initLang()
end

function OLegendBattleSettlementCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendBattleSettlementCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OLegendBattleSettlementCell_ui

