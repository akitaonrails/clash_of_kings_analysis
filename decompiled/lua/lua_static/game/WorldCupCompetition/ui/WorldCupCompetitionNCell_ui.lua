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
local WorldCupCompetitionNCell_ui = class("WorldCupCompetitionNCell_ui")

--#ui propertys


--#function
function WorldCupCompetitionNCell_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionNCell_ui.new()
	CustomUtility:LoadUi("WorldCupCompetitionNCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionNCell_ui:initLang()
end

function WorldCupCompetitionNCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionNCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WorldCupCompetitionNCell_ui

