----------------------------
-- Author: Elex
-- Date: 2021-11-24 Wednesday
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
local DragonBattleS8QuizBetMainView_ui = class("DragonBattleS8QuizBetMainView_ui")

--#ui propertys


--#function
function DragonBattleS8QuizBetMainView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8QuizBetMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8QuizBetMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS8QuizBetMainView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "10200675")
	LabelSmoker:setText(self.m_lblTimeTip1, "10200402")
	LabelSmoker:setText(self.m_curPoints, "10200681")
	LabelSmoker:setText(self.m_lblTimeTip3, "10200680")
	LabelSmoker:setText(self.m_lblTimeTip2, "10200679")
	LabelSmoker:setText(self.m_lblBetFinal, "10200678")
end

function DragonBattleS8QuizBetMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8QuizBetMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8QuizBetMainView_ui:onClickItemDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItemDetailBtn", pSender, event)
end

function DragonBattleS8QuizBetMainView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS8QuizBetMainView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function DragonBattleS8QuizBetMainView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8QuizBetMainView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8QuizBetMainView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8QuizBetMainView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8QuizBetMainView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8QuizBetMainView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8QuizBetMainView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function DragonBattleS8QuizBetMainView_ui:onClickBetFinalBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBetFinalBtn", pSender, event)
end

function DragonBattleS8QuizBetMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.S8.QuizBet.DragonBattleS8QuizBetMainCell", 1, 8, "DragonBattleS8QuizBetMainCell")
end

function DragonBattleS8QuizBetMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS8QuizBetMainView_ui

