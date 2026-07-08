----------------------------
-- Author: Elex
-- Date: 2025-10-13 Monday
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
local TradeCaravanPreTipView_ui = class("TradeCaravanPreTipView_ui")

--#ui propertys


--#function
function TradeCaravanPreTipView_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanPreTipView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("TradeCaravanPreTipView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanPreTipView_ui:initLang()
	LabelSmoker:setText(self.m_ruleLabel, "52525637")
	ButtonSmoker:setText(self.m_btnOK, "101313")
end

function TradeCaravanPreTipView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanPreTipView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanPreTipView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function TradeCaravanPreTipView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TradeCaravanPreTipView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

return TradeCaravanPreTipView_ui

