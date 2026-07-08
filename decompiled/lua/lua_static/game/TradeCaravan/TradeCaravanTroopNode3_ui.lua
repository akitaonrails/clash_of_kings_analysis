----------------------------
-- Author: Elex
-- Date: 2025-09-23 Tuesday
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
local TradeCaravanTroopNode3_ui = class("TradeCaravanTroopNode3_ui")

--#ui propertys


--#function
function TradeCaravanTroopNode3_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanTroopNode3_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TradeCaravanTroopNode3.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanTroopNode3_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "53109916")
end

function TradeCaravanTroopNode3_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanTroopNode3_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanTroopNode3_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function TradeCaravanTroopNode3_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function TradeCaravanTroopNode3_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

return TradeCaravanTroopNode3_ui

