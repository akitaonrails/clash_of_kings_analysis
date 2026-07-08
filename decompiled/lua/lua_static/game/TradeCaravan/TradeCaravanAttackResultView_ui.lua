----------------------------
-- Author: Elex
-- Date: 2025-10-15 Wednesday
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
local TradeCaravanAttackResultView_ui = class("TradeCaravanAttackResultView_ui")

--#ui propertys


--#function
function TradeCaravanAttackResultView_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanAttackResultView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TradeCaravanAttackResultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanAttackResultView_ui:initLang()
	LabelSmoker:setText(self.m_lbDesLose, "53109985")
	ButtonSmoker:setText(self.m_btnOkLose, "53109984")
	ButtonSmoker:setText(self.m_btnWin, "53109984")
end

function TradeCaravanAttackResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanAttackResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanAttackResultView_ui:onClickDetil(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetil", pSender, event)
end

function TradeCaravanAttackResultView_ui:onClickDetil(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetil", pSender, event)
end

return TradeCaravanAttackResultView_ui

