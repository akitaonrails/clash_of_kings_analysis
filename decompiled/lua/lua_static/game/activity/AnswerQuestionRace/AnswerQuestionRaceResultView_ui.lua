----------------------------
-- Author: Elex
-- Date: 2019-10-21 Monday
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
local AnswerQuestionRaceResultView_ui = class("AnswerQuestionRaceResultView_ui")

--#ui propertys


--#function
function AnswerQuestionRaceResultView_ui:create(owner, viewType, paramTable)
	local ret = AnswerQuestionRaceResultView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AnswerQuestionRaceResultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AnswerQuestionRaceResultView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF13, "650437")
	LabelSmoker:setText(self.m_nafuDesc, "650439")
	LabelSmoker:setText(self.m_desc1Label, "650438")
	LabelSmoker:setText(self.m_pLabelTTF14, "650440")
	LabelSmoker:setText(self.m_pLabelTTF8, "650443")
	LabelSmoker:setText(self.m_topPercentLabel, "650442")
end

function AnswerQuestionRaceResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AnswerQuestionRaceResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AnswerQuestionRaceResultView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return AnswerQuestionRaceResultView_ui

