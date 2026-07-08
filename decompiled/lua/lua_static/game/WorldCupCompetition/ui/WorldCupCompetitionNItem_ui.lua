----------------------------
-- Author: Elex
-- Date: 2026-05-19 Tuesday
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
local WorldCupCompetitionNItem_ui = class("WorldCupCompetitionNItem_ui")

--#ui propertys


--#function
function WorldCupCompetitionNItem_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionNItem_ui.new()
	CustomUtility:LoadUi("WorldCupCompetitionNItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionNItem_ui:initLang()
	LabelSmoker:setText(self.m_personLab1, "53171839")
end

function WorldCupCompetitionNItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionNItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WorldCupCompetitionNItem_ui

