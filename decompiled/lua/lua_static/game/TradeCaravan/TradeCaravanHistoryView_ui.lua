----------------------------
-- Author: Elex
-- Date: 2025-08-26 Tuesday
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
local TradeCaravanHistoryView_ui = class("TradeCaravanHistoryView_ui")

--#ui propertys


--#function
function TradeCaravanHistoryView_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanHistoryView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("TradeCaravanHistoryView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TradeCaravanHistoryView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "53109924")
	LabelSmoker:setText(self.m_lbLeft, "53109925")
	LabelSmoker:setText(self.m_lbRight, "53109926")
end

function TradeCaravanHistoryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanHistoryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanHistoryView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function TradeCaravanHistoryView_ui:onLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftClick", pSender, event)
end

function TradeCaravanHistoryView_ui:onRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightClick", pSender, event)
end

function TradeCaravanHistoryView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView1", "game.TradeCaravan.TradeCaravanHistoryCell", 1, 10, "TradeCaravanHistoryCell")
	TableViewSmoker:createView(self, "m_tableView2", "game.TradeCaravan.TradeCaravanHistoryCell", 1, 10, "TradeCaravanHistoryCell")
end

function TradeCaravanHistoryView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TradeCaravanHistoryView_ui

