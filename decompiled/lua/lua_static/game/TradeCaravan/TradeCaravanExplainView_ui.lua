----------------------------
-- Author: Elex
-- Date: 2025-09-10 Wednesday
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
local TradeCaravanExplainView_ui = class("TradeCaravanExplainView_ui")

--#ui propertys


--#function
function TradeCaravanExplainView_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanExplainView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TradeCaravanExplainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TradeCaravanExplainView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "53109947")
	LabelSmoker:setText(self.m_lbLeft, "53109948")
	LabelSmoker:setText(self.m_lbRight, "53109949")
	LabelSmoker:setText(self.m_lbDesc, "53109975")
	LabelSmoker:setText(self.m_pLabelTTF15, "53109976")
	LabelSmoker:setText(self.m_pLabelTTF16, "53109977")
end

function TradeCaravanExplainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanExplainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanExplainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function TradeCaravanExplainView_ui:onLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftClick", pSender, event)
end

function TradeCaravanExplainView_ui:onRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightClick", pSender, event)
end

function TradeCaravanExplainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.TradeCaravan.TradeCaravanProbCell", 1, 10, "TradeCaravanProbCell")
end

function TradeCaravanExplainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TradeCaravanExplainView_ui

