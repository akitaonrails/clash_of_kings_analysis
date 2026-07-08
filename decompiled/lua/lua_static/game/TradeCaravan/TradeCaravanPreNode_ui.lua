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
local TradeCaravanPreNode_ui = class("TradeCaravanPreNode_ui")

--#ui propertys


--#function
function TradeCaravanPreNode_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanPreNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TradeCaravanPreNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanPreNode_ui:initLang()
	LabelSmoker:setText(self.m_lbState, "10300007")
	LabelSmoker:setText(self.m_lblReward, "52512566")
	LabelSmoker:setText(self.m_lblReward2, "52512566")
end

function TradeCaravanPreNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanPreNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanPreNode_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

return TradeCaravanPreNode_ui

