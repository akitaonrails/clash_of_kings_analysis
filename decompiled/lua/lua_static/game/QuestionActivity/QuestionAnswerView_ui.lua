----------------------------
-- Author: Elex
-- Date: 2018-04-04 Wednesday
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
local QuestionAnswerView_ui = class("QuestionAnswerView_ui")

--#ui propertys


--#function
function QuestionAnswerView_ui:create(owner, viewType, paramTable)
	local ret = QuestionAnswerView_ui.new()
	CustomUtility:LoadUi("QuestionAnswerView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuestionAnswerView_ui:initLang()
	LabelSmoker:setText(self.m_eTitleLabel, "4510052")
	LabelSmoker:setText(self.m_eDesLabel, "4510064")
end

function QuestionAnswerView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuestionAnswerView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuestionAnswerView_ui:onAButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAButtonClick", pSender, event)
end

function QuestionAnswerView_ui:onBButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBButtonClick", pSender, event)
end

function QuestionAnswerView_ui:onCButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCButtonClick", pSender, event)
end

function QuestionAnswerView_ui:onDButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDButtonClick", pSender, event)
end

function QuestionAnswerView_ui:onCardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCardButtonClick", pSender, event)
end

function QuestionAnswerView_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function QuestionAnswerView_ui:onRankButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankButtonClick", pSender, event)
end

function QuestionAnswerView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return QuestionAnswerView_ui

