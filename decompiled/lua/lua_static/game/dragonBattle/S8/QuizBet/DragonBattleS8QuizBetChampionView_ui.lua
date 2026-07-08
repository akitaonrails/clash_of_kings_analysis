----------------------------
-- Author: Elex
-- Date: 2021-03-03 Wednesday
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
local DragonBattleS8QuizBetChampionView_ui = class("DragonBattleS8QuizBetChampionView_ui")

--#ui propertys


--#function
function DragonBattleS8QuizBetChampionView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8QuizBetChampionView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8QuizBetChampionView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8QuizBetChampionView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "10200680")
	LabelSmoker:setText(self.m_lblBetPool, "10200685")
	LabelSmoker:setText(self.m_desLabel1, "10200694")
	LabelSmoker:setText(self.m_desLabel2, "10200695")
	ButtonSmoker:setText(self.m_btnDonate, "10200696")
end

function DragonBattleS8QuizBetChampionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8QuizBetChampionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8QuizBetChampionView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function DragonBattleS8QuizBetChampionView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS8QuizBetChampionView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function DragonBattleS8QuizBetChampionView_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

return DragonBattleS8QuizBetChampionView_ui

