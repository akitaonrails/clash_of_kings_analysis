----------------------------
-- Author: Elex
-- Date: 2025-03-10 Monday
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
local QuizBetMainView_ui = class("QuizBetMainView_ui")

--#ui propertys


--#function
function QuizBetMainView_ui:create(owner, viewType, paramTable)
	local ret = QuizBetMainView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("QuizBetMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuizBetMainView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52133144")
end

function QuizBetMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuizBetMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuizBetMainView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function QuizBetMainView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function QuizBetMainView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function QuizBetMainView_ui:onClickBet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBet", pSender, event)
end

function QuizBetMainView_ui:onClickHistory(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHistory", pSender, event)
end

function QuizBetMainView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function QuizBetMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tabTableView1", "game.CommonPopup.QuizBet.view.QuizBetMainTabCell", 0, 8, "QuizBetMainTabCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.CommonPopup.QuizBet.view.QuizBetQuestionCell", 1, 8, "QuizBetQuestionCell")
end

function QuizBetMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuizBetMainView_ui

