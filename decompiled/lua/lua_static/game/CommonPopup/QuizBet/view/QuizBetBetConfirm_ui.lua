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
local QuizBetBetConfirm_ui = class("QuizBetBetConfirm_ui")

--#ui propertys


--#function
function QuizBetBetConfirm_ui:create(owner, viewType, paramTable)
	local ret = QuizBetBetConfirm_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("QuizBetBetConfirm.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuizBetBetConfirm_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "10200683")
end

function QuizBetBetConfirm_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuizBetBetConfirm_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuizBetBetConfirm_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function QuizBetBetConfirm_ui:onClickBet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBet", pSender, event)
end

function QuizBetBetConfirm_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

return QuizBetBetConfirm_ui

