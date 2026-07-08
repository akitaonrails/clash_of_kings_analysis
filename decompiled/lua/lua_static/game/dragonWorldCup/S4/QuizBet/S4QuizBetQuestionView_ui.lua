----------------------------
-- Author: Elex
-- Date: 2021-06-15 Tuesday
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
local S4QuizBetQuestionView_ui = class("S4QuizBetQuestionView_ui")

--#ui propertys


--#function
function S4QuizBetQuestionView_ui:create(owner, viewType, paramTable)
	local ret = S4QuizBetQuestionView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4QuizBetQuestionView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function S4QuizBetQuestionView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52133144")
	LabelSmoker:setText(self.m_lblBetPool, "10200685")
end

function S4QuizBetQuestionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4QuizBetQuestionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4QuizBetQuestionView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function S4QuizBetQuestionView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function S4QuizBetQuestionView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonWorldCup.S4.QuizBet.S4QuizBetQuestionCell", 1, 5, "DragonWorldCupS4QuizBetQuestionCell")
end

function S4QuizBetQuestionView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return S4QuizBetQuestionView_ui

