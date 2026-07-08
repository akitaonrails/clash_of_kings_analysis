----------------------------
-- Author: Elex
-- Date: 2026-06-02 Tuesday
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
local WorldCupCompetitionOrdinary_ui = class("WorldCupCompetitionOrdinary_ui")

--#ui propertys


--#function
function WorldCupCompetitionOrdinary_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionOrdinary_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WorldCupCompetitionOrdinary.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionOrdinary_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF61, "53171817")
	LabelSmoker:setText(self.m_pLabelTTF62, "45000316")
	LabelSmoker:setText(self.m_timeDesLab, "53171804")
	LabelSmoker:setText(self.m_pLabelTTF68, "53171806")
end

function WorldCupCompetitionOrdinary_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionOrdinary_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCupCompetitionOrdinary_ui:onMenuClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMenuClick", pSender, event)
end

function WorldCupCompetitionOrdinary_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function WorldCupCompetitionOrdinary_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function WorldCupCompetitionOrdinary_ui:onResultClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onResultClick", pSender, event)
end

function WorldCupCompetitionOrdinary_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function WorldCupCompetitionOrdinary_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function WorldCupCompetitionOrdinary_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function WorldCupCompetitionOrdinary_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function WorldCupCompetitionOrdinary_ui:onClickHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelpClick", pSender, event)
end

function WorldCupCompetitionOrdinary_ui:onControlButton65(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton65", pSender, event)
end

function WorldCupCompetitionOrdinary_ui:onControlButton66(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton66", pSender, event)
end

function WorldCupCompetitionOrdinary_ui:onControlButton69(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton69", pSender, event)
end

function WorldCupCompetitionOrdinary_ui:onPlaceBetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPlaceBetClick", pSender, event)
end

return WorldCupCompetitionOrdinary_ui

