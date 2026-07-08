----------------------------
-- Author: Elex
-- Date: 2025-10-17 Friday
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
local TradeCaravanDetailCarView_ui = class("TradeCaravanDetailCarView_ui")

--#ui propertys


--#function
function TradeCaravanDetailCarView_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanDetailCarView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TradeCaravanDetailCarView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TradeCaravanDetailCarView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "10200464")
	LabelSmoker:setText(self.m_pLabelTTF63, "53109919")
	LabelSmoker:setText(self.m_lbEmptyHistory, "53109920")
	ButtonSmoker:setText(self.m_btnGoto, "53109911")
	ButtonSmoker:setText(self.m_btnAttack, "53109914")
end

function TradeCaravanDetailCarView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanDetailCarView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanDetailCarView_ui:onClickHead(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHead", pSender, event)
end

function TradeCaravanDetailCarView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function TradeCaravanDetailCarView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function TradeCaravanDetailCarView_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function TradeCaravanDetailCarView_ui:onClickAttack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAttack", pSender, event)
end

function TradeCaravanDetailCarView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.TradeCaravan.TradeCaravanAtkHistoryCell", 1, 10, "TradeCaravanAtkHistoryCell")
end

function TradeCaravanDetailCarView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TradeCaravanDetailCarView_ui

