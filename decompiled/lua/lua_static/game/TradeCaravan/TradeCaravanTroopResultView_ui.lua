----------------------------
-- Author: Elex
-- Date: 2025-10-22 Wednesday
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
local TradeCaravanTroopResultView_ui = class("TradeCaravanTroopResultView_ui")

--#ui propertys


--#function
function TradeCaravanTroopResultView_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanTroopResultView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TradeCaravanTroopResultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanTroopResultView_ui:initLang()
	LabelSmoker:setText(self.m_lbHint, "53109983")
	ButtonSmoker:setText(self.m_btnOk, "53109984")
end

function TradeCaravanTroopResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanTroopResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanTroopResultView_ui:onClickOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOk", pSender, event)
end

return TradeCaravanTroopResultView_ui

