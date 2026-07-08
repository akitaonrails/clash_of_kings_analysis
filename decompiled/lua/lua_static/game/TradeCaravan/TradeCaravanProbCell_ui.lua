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
local TradeCaravanProbCell_ui = class("TradeCaravanProbCell_ui")

--#ui propertys


--#function
function TradeCaravanProbCell_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanProbCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TradeCaravanProbCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanProbCell_ui:initLang()
end

function TradeCaravanProbCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanProbCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TradeCaravanProbCell_ui

