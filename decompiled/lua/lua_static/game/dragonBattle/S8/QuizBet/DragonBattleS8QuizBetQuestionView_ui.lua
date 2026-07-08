----------------------------
-- Author: Elex
-- Date: 2021-01-27 Wednesday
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
local DragonBattleS8QuizBetQuestionView_ui = class("DragonBattleS8QuizBetQuestionView_ui")

--#ui propertys


--#function
function DragonBattleS8QuizBetQuestionView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8QuizBetQuestionView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8QuizBetQuestionView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS8QuizBetQuestionView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "10200675")
	LabelSmoker:setText(self.m_lblBetPool, "10200685")
end

function DragonBattleS8QuizBetQuestionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8QuizBetQuestionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8QuizBetQuestionView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function DragonBattleS8QuizBetQuestionView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function DragonBattleS8QuizBetQuestionView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetQuestionCell", 1, 5, "DragonBattleS8QuizBetQuestionCell")
end

function DragonBattleS8QuizBetQuestionView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS8QuizBetQuestionView_ui

