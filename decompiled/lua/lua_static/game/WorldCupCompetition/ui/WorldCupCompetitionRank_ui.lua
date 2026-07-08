----------------------------
-- Author: Elex
-- Date: 2026-05-26 Tuesday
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
local WorldCupCompetitionRank_ui = class("WorldCupCompetitionRank_ui")

--#ui propertys


--#function
function WorldCupCompetitionRank_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionRank_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WorldCupCompetitionRank.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionRank_ui:initLang()
	LabelSmoker:setText(self.m_mainTitle, "53171837")
	LabelSmoker:setText(self.m_pLabelTTF48, "170008")
	LabelSmoker:setText(self.m_pLabelTTF49, "170009")
	LabelSmoker:setText(self.m_pLabelTTF50, "53171836")
	LabelSmoker:setText(self.m_pLabelTTF61, "53171817")
end

function WorldCupCompetitionRank_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionRank_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCupCompetitionRank_ui:onResultClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onResultClick", pSender, event)
end

return WorldCupCompetitionRank_ui

