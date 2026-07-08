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
local GameKnowledgeRank_ui = class("GameKnowledgeRank_ui")

--#ui propertys


--#function
function GameKnowledgeRank_ui:create(owner, viewType, paramTable)
	local ret = GameKnowledgeRank_ui.new()
	CustomUtility:LoadUi("GameKnowledgeRank.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GameKnowledgeRank_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "160694")
end

function GameKnowledgeRank_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GameKnowledgeRank_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GameKnowledgeRank_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

return GameKnowledgeRank_ui

