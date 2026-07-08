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
local QuizBetHistoryView_ui = class("QuizBetHistoryView_ui")

--#ui propertys


--#function
function QuizBetHistoryView_ui:create(owner, viewType, paramTable)
	local ret = QuizBetHistoryView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("QuizBetHistoryView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuizBetHistoryView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52133144")
end

function QuizBetHistoryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuizBetHistoryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuizBetHistoryView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function QuizBetHistoryView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function QuizBetHistoryView_ui:onClickItemDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItemDetailBtn", pSender, event)
end

return QuizBetHistoryView_ui

