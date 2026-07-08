----------------------------
-- Author: Elex
-- Date: 2021-03-12 Friday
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
local GameKnowledgeQuestionView_ui = class("GameKnowledgeQuestionView_ui")

--#ui propertys


--#function
function GameKnowledgeQuestionView_ui:create(owner, viewType, paramTable)
	local ret = GameKnowledgeQuestionView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GameKnowledgeQuestionView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GameKnowledgeQuestionView_ui:initLang()
	LabelSmoker:setText(self.m_lblQ3, "52101092")
	ButtonSmoker:setText(self.m_btnMake, "52101093")
	ButtonSmoker:setText(self.m_btnNext, "52101088")
	ButtonSmoker:setText(self.m_btnBeginAnswer, "52101087")
end

function GameKnowledgeQuestionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GameKnowledgeQuestionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GameKnowledgeQuestionView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function GameKnowledgeQuestionView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function GameKnowledgeQuestionView_ui:onClickChooseMake(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseMake", pSender, event)
end

function GameKnowledgeQuestionView_ui:onClickChooseMake(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseMake", pSender, event)
end

function GameKnowledgeQuestionView_ui:onClickMake(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMake", pSender, event)
end

function GameKnowledgeQuestionView_ui:onClickChooseAnswer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseAnswer", pSender, event)
end

function GameKnowledgeQuestionView_ui:onClickChooseAnswer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseAnswer", pSender, event)
end

function GameKnowledgeQuestionView_ui:onClickNext(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNext", pSender, event)
end

function GameKnowledgeQuestionView_ui:onClickBeginAnswer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBeginAnswer", pSender, event)
end

return GameKnowledgeQuestionView_ui

