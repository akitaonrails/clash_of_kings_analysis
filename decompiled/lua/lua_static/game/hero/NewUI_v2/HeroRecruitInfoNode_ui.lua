----------------------------
-- Author: Elex
-- Date: 2021-01-25 Monday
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
local HeroRecruitInfoNode_ui = class("HeroRecruitInfoNode_ui")

--#ui propertys


--#function
function HeroRecruitInfoNode_ui:create(owner, viewType, paramTable)
	local ret = HeroRecruitInfoNode_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroRecruitInfoNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroRecruitInfoNode_ui:initLang()
	LabelSmoker:setText(self.m_rank, "221103")
	LabelSmoker:setText(self.m_heroRecruitPoints, "660006")
	LabelSmoker:setText(self.m_lblGoal1, "5602122")
	LabelSmoker:setText(self.m_lblGoal2, "5602123")
	LabelSmoker:setText(self.m_lblHeroesInfo, "5602124")
	LabelSmoker:setText(self.m_colorTitle_1, "660007")
	LabelSmoker:setText(self.m_colorTitle_2, "660008")
	LabelSmoker:setText(self.m_colorTitle_3, "660009")
	LabelSmoker:setText(self.m_colorTitle_4, "660010")
	LabelSmoker:setText(self.m_colorTitle_5, "660011")
	LabelSmoker:setText(self.m_colorTitle_6, "660012")
	LabelSmoker:setText(self.m_lblPointRules, "5602125")
	LabelSmoker:setText(self.m_lblPointDes1, "660013")
	LabelSmoker:setText(self.m_lblPointDes2, "660013")
	ButtonSmoker:setText(self.m_heroRecruitBtn, "153992")
	MarqueeSmoker:setText(self.m_lblRankAll, "5602121")
	MarqueeSmoker:setText(self.m_lblRankLocal, "5602120")
end

function HeroRecruitInfoNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecruitInfoNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroRecruitInfoNode_ui:onClickRankLocal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankLocal", pSender, event)
end

function HeroRecruitInfoNode_ui:onClickRankAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankAll", pSender, event)
end

function HeroRecruitInfoNode_ui:onClickHeroRecruit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroRecruit", pSender, event)
end

return HeroRecruitInfoNode_ui

