----------------------------
-- Author: Elex
-- Date: 2019-10-23 Wednesday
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
local AnswerQuestionRaceView_ui = class("AnswerQuestionRaceView_ui")

--#ui propertys


--#function
function AnswerQuestionRaceView_ui:create(owner, viewType, paramTable)
	local ret = AnswerQuestionRaceView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AnswerQuestionRaceView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AnswerQuestionRaceView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF82, "650445")
	LabelSmoker:setText(self.m_totalPlayersLabel11, "650455")
	LabelSmoker:setText(self.m_lastPlayersLabel11, "650456")
	LabelSmoker:setText(self.m_lifeDescLabel, "650435")
	LabelSmoker:setText(self.m_awardLabel111, "650433")
	LabelSmoker:setText(self.m_lifeLabel111, "650434")
	LabelSmoker:setText(self.m_nextQuestionTimerDescLabel, "150946")
end

function AnswerQuestionRaceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AnswerQuestionRaceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AnswerQuestionRaceView_ui:onClickSection1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSection1", pSender, event)
end

function AnswerQuestionRaceView_ui:onClickSection2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSection2", pSender, event)
end

function AnswerQuestionRaceView_ui:onControlButton89(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton89", pSender, event)
end

function AnswerQuestionRaceView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return AnswerQuestionRaceView_ui

