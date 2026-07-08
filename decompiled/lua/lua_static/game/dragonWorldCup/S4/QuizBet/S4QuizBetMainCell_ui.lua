----------------------------
-- Author: Elex
-- Date: 2021-03-16 Tuesday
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
local S4QuizBetMainCell_ui = class("S4QuizBetMainCell_ui")

--#ui propertys


--#function
function S4QuizBetMainCell_ui:create(owner, viewType, paramTable)
	local ret = S4QuizBetMainCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4QuizBetMainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function S4QuizBetMainCell_ui:initLang()
	LabelSmoker:setText(self.m_lblBet1, "10200678")
	LabelSmoker:setText(self.m_lblBet2, "10200677")
end

function S4QuizBetMainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4QuizBetMainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4QuizBetMainCell_ui:onClickBetBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBetBtn", pSender, event)
end

function S4QuizBetMainCell_ui:onClickResultBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResultBtn", pSender, event)
end

return S4QuizBetMainCell_ui

