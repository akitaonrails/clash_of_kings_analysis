----------------------------
-- Author: Elex
-- Date: 2019-12-09 Monday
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
local AnswerQuestionRacePrepareView_ui = class("AnswerQuestionRacePrepareView_ui")

--#ui propertys


--#function
function AnswerQuestionRacePrepareView_ui:create(owner, viewType, paramTable)
	local ret = AnswerQuestionRacePrepareView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AnswerQuestionRacePrepareView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AnswerQuestionRacePrepareView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF82, "650445")
	LabelSmoker:setText(self.m_prepareDescLabel, "650444")
end

function AnswerQuestionRacePrepareView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AnswerQuestionRacePrepareView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AnswerQuestionRacePrepareView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return AnswerQuestionRacePrepareView_ui

