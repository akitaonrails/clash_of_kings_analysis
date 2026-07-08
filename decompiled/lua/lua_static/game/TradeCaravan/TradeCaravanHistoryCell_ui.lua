----------------------------
-- Author: Elex
-- Date: 2025-11-10 Monday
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
local TradeCaravanHistoryCell_ui = class("TradeCaravanHistoryCell_ui")

--#ui propertys


--#function
function TradeCaravanHistoryCell_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanHistoryCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TradeCaravanHistoryCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanHistoryCell_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "53110004")
	LabelSmoker:setText(self.m_lb3, "53110005")
end

function TradeCaravanHistoryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanHistoryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanHistoryCell_ui:onClickReport1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReport1", pSender, event)
end

function TradeCaravanHistoryCell_ui:onClickReport2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReport2", pSender, event)
end

return TradeCaravanHistoryCell_ui

