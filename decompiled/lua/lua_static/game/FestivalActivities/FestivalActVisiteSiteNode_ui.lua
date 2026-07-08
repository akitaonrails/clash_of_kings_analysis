----------------------------
-- Author: Elex
-- Date: 2020-03-13 Friday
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
local FestivalActVisiteSiteNode_ui = class("FestivalActVisiteSiteNode_ui")

--#ui propertys


--#function
function FestivalActVisiteSiteNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActVisiteSiteNode_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("FestivalActVisiteSiteNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActVisiteSiteNode_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "681672")
	LabelSmoker:setText(self.m_lbGo1, "106228")
	LabelSmoker:setText(self.m_lbGo2, "106228")
	LabelSmoker:setText(self.m_lbGo3, "106228")
	LabelSmoker:setText(self.m_lbGo4, "106228")
	ButtonSmoker:setText(self.m_btnGo, "106228")
	ButtonSmoker:setText(self.m_btnShare, "107098")
end

function FestivalActVisiteSiteNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActVisiteSiteNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActVisiteSiteNode_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onBtnRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRankClick", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onClickExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplore", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onBtnBoxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBoxClick", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onClickExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplore", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onBtnBoxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBoxClick", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onClickExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplore", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onBtnBoxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBoxClick", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onClickExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplore", pSender, event)
end

function FestivalActVisiteSiteNode_ui:onBtnBoxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBoxClick", pSender, event)
end

return FestivalActVisiteSiteNode_ui

