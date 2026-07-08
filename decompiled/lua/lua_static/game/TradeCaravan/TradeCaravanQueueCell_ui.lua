----------------------------
-- Author: Elex
-- Date: 2025-09-24 Wednesday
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
local TradeCaravanQueueCell_ui = class("TradeCaravanQueueCell_ui")

--#ui propertys


--#function
function TradeCaravanQueueCell_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanQueueCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("TradeCaravanQueueCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanQueueCell_ui:initLang()
end

function TradeCaravanQueueCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanQueueCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanQueueCell_ui:onCDClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCDClick", pSender, event)
end

return TradeCaravanQueueCell_ui

