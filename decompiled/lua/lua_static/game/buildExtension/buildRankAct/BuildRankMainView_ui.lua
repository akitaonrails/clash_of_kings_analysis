----------------------------
-- Author: Elex
-- Date: 2019-07-25 Thursday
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
local BuildRankMainView_ui = class("BuildRankMainView_ui")

--#ui propertys


--#function
function BuildRankMainView_ui:create(owner, viewType, paramTable)
	local ret = BuildRankMainView_ui.new()
	CustomUtility:LoadUi("BuildRankMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BuildRankMainView_ui:initLang()
	LabelSmoker:setText(self.m_myHeroTitle, "195002")
	LabelSmoker:setText(self.m_globalRankTitle, "195003")
	LabelSmoker:setText(self.m_localRankTitle, "195004")
	LabelSmoker:setText(self.m_totalHeroRecruitPoints, "660015")
end

function BuildRankMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuildRankMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BuildRankMainView_ui:onClickMyCityBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMyCityBtn", pSender, event)
end

function BuildRankMainView_ui:onClickGlobalRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGlobalRankBtn", pSender, event)
end

function BuildRankMainView_ui:onClickLocalRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLocalRankBtn", pSender, event)
end

return BuildRankMainView_ui

