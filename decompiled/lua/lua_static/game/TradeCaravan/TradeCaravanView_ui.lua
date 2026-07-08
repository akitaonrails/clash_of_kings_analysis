----------------------------
-- Author: Elex
-- Date: 2025-09-28 Sunday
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
local TradeCaravanView_ui = class("TradeCaravanView_ui")

--#ui propertys


--#function
function TradeCaravanView_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TradeCaravanView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanView_ui:initLang()
	LabelSmoker:setText(self.m_lbLeft, "53109902")
	LabelSmoker:setText(self.m_lbRight, "53109903")
	LabelSmoker:setText(self.m_lbRfresh, "104932")
	LabelSmoker:setText(self.m_lbHide, "173317")
	LabelSmoker:setText(self.m_pLabelTTF134, "53109924")
	LabelSmoker:setText(self.m_lbEndTitle, "53109899")
	LabelSmoker:setText(self.m_pLabelTTF144, "53109924")
end

function TradeCaravanView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanView_ui:onLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftClick", pSender, event)
end

function TradeCaravanView_ui:onRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightClick", pSender, event)
end

function TradeCaravanView_ui:onClickRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefresh", pSender, event)
end

function TradeCaravanView_ui:onClickHide(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHide", pSender, event)
end

function TradeCaravanView_ui:onClickHistory(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHistory", pSender, event)
end

function TradeCaravanView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function TradeCaravanView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function TradeCaravanView_ui:onClickHistory(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHistory", pSender, event)
end

function TradeCaravanView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

return TradeCaravanView_ui

