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
local S4QuizBetMainView_ui = class("S4QuizBetMainView_ui")

--#ui propertys


--#function
function S4QuizBetMainView_ui:create(owner, viewType, paramTable)
	local ret = S4QuizBetMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4QuizBetMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function S4QuizBetMainView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52133144")
	LabelSmoker:setText(self.m_lblTimeTip1, "10200402")
	LabelSmoker:setText(self.m_curPoints, "10200681")
	LabelSmoker:setText(self.m_lblTimeTip3, "10200680")
	LabelSmoker:setText(self.m_lblTimeTip2, "10200679")
	LabelSmoker:setText(self.m_lblBetFinal, "10200678")
end

function S4QuizBetMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4QuizBetMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4QuizBetMainView_ui:onClickItemDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItemDetailBtn", pSender, event)
end

function S4QuizBetMainView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function S4QuizBetMainView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function S4QuizBetMainView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4QuizBetMainView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4QuizBetMainView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4QuizBetMainView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4QuizBetMainView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4QuizBetMainView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4QuizBetMainView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function S4QuizBetMainView_ui:onClickBetFinalBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBetFinalBtn", pSender, event)
end

function S4QuizBetMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonWorldCup.S4.QuizBet.S4QuizBetMainCell", 1, 8, "DragonWorldCupS4QuizBetMainCell")
end

function S4QuizBetMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return S4QuizBetMainView_ui

