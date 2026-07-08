----------------------------
-- Author: Elex
-- Date: 2022-12-26 Monday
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
local QuizBetRankView_ui = class("QuizBetRankView_ui")

--#ui propertys


--#function
function QuizBetRankView_ui:create(owner, viewType, paramTable)
	local ret = QuizBetRankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("QuizBetRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuizBetRankView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "623985")
end

function QuizBetRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuizBetRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuizBetRankView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function QuizBetRankView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function QuizBetRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.CommonPopup.QuizBet.view.QuizBetRankCell", 1, 5, "QuizBetRankCell")
end

function QuizBetRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuizBetRankView_ui

