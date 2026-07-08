----------------------------
-- Author: Elex
-- Date: 2019-06-27 Thursday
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
local HeroRecruitRankView_ui = class("HeroRecruitRankView_ui")

--#ui propertys


--#function
function HeroRecruitRankView_ui:create(owner, viewType, paramTable)
	local ret = HeroRecruitRankView_ui.new()
	CustomUtility:LoadUi("HeroRecruitRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroRecruitRankView_ui:initLang()
	LabelSmoker:setText(self.m_myHeroTitle, "660002")
	LabelSmoker:setText(self.m_globalRankTitle, "221101")
	LabelSmoker:setText(self.m_localRankTitle, "140460")
	LabelSmoker:setText(self.m_totalHeroRecruitPoints, "660015")
	ButtonSmoker:setText(self.m_heroListBtn, "169601")
end

function HeroRecruitRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecruitRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroRecruitRankView_ui:onClickMyHeroBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMyHeroBtn", pSender, event)
end

function HeroRecruitRankView_ui:onClickGlobalRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGlobalRankBtn", pSender, event)
end

function HeroRecruitRankView_ui:onClickLocalRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLocalRankBtn", pSender, event)
end

function HeroRecruitRankView_ui:onClickHeroList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroList", pSender, event)
end

return HeroRecruitRankView_ui

