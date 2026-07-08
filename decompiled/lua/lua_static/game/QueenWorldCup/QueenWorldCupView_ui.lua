----------------------------
-- Author: Elex
-- Date: 2019-10-15 Tuesday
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
local QueenWorldCupView_ui = class("QueenWorldCupView_ui")

--#ui propertys


--#function
function QueenWorldCupView_ui:create(owner, viewType, paramTable)
	local ret = QueenWorldCupView_ui.new()
	CustomUtility:LoadUi("QueenWorldCupView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QueenWorldCupView_ui:initLang()
	LabelSmoker:setText(self.m_lblJoin, "623402")
	LabelSmoker:setText(self.m_lblOrganize, "623544")
	LabelSmoker:setText(self.m_lblRule, "623404")
	LabelSmoker:setText(self.m_titleTxt, "623401")
	LabelSmoker:setText(self.m_lblRuleTitle, "4249874")
	LabelSmoker:setText(self.m_lblPhase1, "623446")
	LabelSmoker:setText(self.m_lblPhase2, "623447")
	LabelSmoker:setText(self.m_lblPhase3, "623448")
	LabelSmoker:setText(self.m_lblPhase4, "623449")
end

function QueenWorldCupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QueenWorldCupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QueenWorldCupView_ui:onBtnJoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnJoin", pSender, event)
end

function QueenWorldCupView_ui:onBtnOrganize(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnOrganize", pSender, event)
end

function QueenWorldCupView_ui:onBtnRule(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRule", pSender, event)
end

function QueenWorldCupView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function QueenWorldCupView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return QueenWorldCupView_ui

