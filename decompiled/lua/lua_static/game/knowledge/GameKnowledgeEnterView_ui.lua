----------------------------
-- Author: Elex
-- Date: 2021-02-05 Friday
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
local GameKnowledgeEnterView_ui = class("GameKnowledgeEnterView_ui")

--#ui propertys


--#function
function GameKnowledgeEnterView_ui:create(owner, viewType, paramTable)
	local ret = GameKnowledgeEnterView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GameKnowledgeEnterView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GameKnowledgeEnterView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52034884")
	LabelSmoker:setText(self.m_lblAnswer1, "52034886")
	LabelSmoker:setText(self.m_lblAnswer2, "52034886")
	LabelSmoker:setText(self.m_lblStudy1, "52034887")
	LabelSmoker:setText(self.m_lblStudy2, "52034887")
	LabelSmoker:setText(self.m_lblMake1, "52034888")
	LabelSmoker:setText(self.m_lblMake2, "52034888")
end

function GameKnowledgeEnterView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GameKnowledgeEnterView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GameKnowledgeEnterView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function GameKnowledgeEnterView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function GameKnowledgeEnterView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function GameKnowledgeEnterView_ui:onClickAnswer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAnswer", pSender, event)
end

function GameKnowledgeEnterView_ui:onClickStudy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStudy", pSender, event)
end

function GameKnowledgeEnterView_ui:onClickMake(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMake", pSender, event)
end

return GameKnowledgeEnterView_ui

