----------------------------
-- Author: Elex
-- Date: 2025-08-19 Tuesday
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
local TradeCaravanExplainCell_ui = class("TradeCaravanExplainCell_ui")

--#ui propertys


--#function
function TradeCaravanExplainCell_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanExplainCell_ui.new()
	CustomUtility:LoadUi("TradeCaravanExplainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanExplainCell_ui:initLang()
end

function TradeCaravanExplainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanExplainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TradeCaravanExplainCell_ui

