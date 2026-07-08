----------------------------
-- Author: Elex
-- Date: 2025-10-20 Monday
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
local TradeCaravanAtkHistoryCell_ui = class("TradeCaravanAtkHistoryCell_ui")

--#ui propertys


--#function
function TradeCaravanAtkHistoryCell_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanAtkHistoryCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TradeCaravanAtkHistoryCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanAtkHistoryCell_ui:initLang()
	LabelSmoker:setText(self.m_lbText2, "53109981")
end

function TradeCaravanAtkHistoryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanAtkHistoryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanAtkHistoryCell_ui:onClickHead(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHead", pSender, event)
end

function TradeCaravanAtkHistoryCell_ui:onClickReport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReport", pSender, event)
end

return TradeCaravanAtkHistoryCell_ui

