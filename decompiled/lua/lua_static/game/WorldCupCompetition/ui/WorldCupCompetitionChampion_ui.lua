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
local WorldCupCompetitionChampion_ui = class("WorldCupCompetitionChampion_ui")

--#ui propertys


--#function
function WorldCupCompetitionChampion_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionChampion_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WorldCupCompetitionChampion.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionChampion_ui:initLang()
	LabelSmoker:setText(self.m_timeDesLab, "53171804")
	LabelSmoker:setText(self.m_pLabelTTF48, "53171805")
end

function WorldCupCompetitionChampion_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionChampion_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCupCompetitionChampion_ui:onClickHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelpClick", pSender, event)
end

function WorldCupCompetitionChampion_ui:onControlButton69(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton69", pSender, event)
end

function WorldCupCompetitionChampion_ui:onPlaceBetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPlaceBetClick", pSender, event)
end

return WorldCupCompetitionChampion_ui

