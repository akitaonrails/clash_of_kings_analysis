----------------------------
-- Author: Elex
-- Date: 2025-08-28 Thursday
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
local TradeCaravanTroopRewardNode_ui = class("TradeCaravanTroopRewardNode_ui")

--#ui propertys


--#function
function TradeCaravanTroopRewardNode_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanTroopRewardNode_ui.new()
	CustomUtility:LoadUi("TradeCaravanTroopRewardNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanTroopRewardNode_ui:initLang()
end

function TradeCaravanTroopRewardNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanTroopRewardNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TradeCaravanTroopRewardNode_ui

