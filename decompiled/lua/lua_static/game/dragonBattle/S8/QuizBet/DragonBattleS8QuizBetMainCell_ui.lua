----------------------------
-- Author: Elex
-- Date: 2021-01-26 Tuesday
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
local DragonBattleS8QuizBetMainCell_ui = class("DragonBattleS8QuizBetMainCell_ui")

--#ui propertys


--#function
function DragonBattleS8QuizBetMainCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8QuizBetMainCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8QuizBetMainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8QuizBetMainCell_ui:initLang()
	LabelSmoker:setText(self.m_lblBet1, "10200678")
	LabelSmoker:setText(self.m_lblBet2, "10200677")
end

function DragonBattleS8QuizBetMainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8QuizBetMainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8QuizBetMainCell_ui:onClickBetBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBetBtn", pSender, event)
end

function DragonBattleS8QuizBetMainCell_ui:onClickResultBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResultBtn", pSender, event)
end

return DragonBattleS8QuizBetMainCell_ui

