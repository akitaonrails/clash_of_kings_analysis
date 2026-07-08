----------------------------
-- Author: Elex
-- Date: 2026-05-21 Thursday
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
local WorldCupCompetitionCell_ui = class("WorldCupCompetitionCell_ui")

--#ui propertys


--#function
function WorldCupCompetitionCell_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionCell_ui.new()
	CustomUtility:LoadUi("WorldCupCompetitionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF35, "53171843")
	LabelSmoker:setText(self.m_personLab1, "53171839")
end

function WorldCupCompetitionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WorldCupCompetitionCell_ui

