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
local FestivalActivitiesAnswerQuestionRaceNode_ui = class("FestivalActivitiesAnswerQuestionRaceNode_ui")

--#ui propertys


--#function
function FestivalActivitiesAnswerQuestionRaceNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesAnswerQuestionRaceNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesAnswerQuestionRaceNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesAnswerQuestionRaceNode_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF20, "650445")
	LabelSmoker:setText(self.m_pLabelTTF22, "650446")
	LabelSmoker:setText(self.m_pLabelTTF18, "650448")
	ButtonSmoker:setText(self.m_gotoBtn, "4249717")
	ButtonSmoker:setText(self.m_listBtn, "670651")
end

function FestivalActivitiesAnswerQuestionRaceNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesAnswerQuestionRaceNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesAnswerQuestionRaceNode_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function FestivalActivitiesAnswerQuestionRaceNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function FestivalActivitiesAnswerQuestionRaceNode_ui:onClickListBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickListBtn", pSender, event)
end

return FestivalActivitiesAnswerQuestionRaceNode_ui

