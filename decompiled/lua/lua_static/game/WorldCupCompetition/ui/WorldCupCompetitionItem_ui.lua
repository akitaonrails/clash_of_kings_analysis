----------------------------
-- Author: Elex
-- Date: 2026-04-30 Thursday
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
local WorldCupCompetitionItem_ui = class("WorldCupCompetitionItem_ui")

--#ui propertys


--#function
function WorldCupCompetitionItem_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionItem_ui.new()
	CustomUtility:LoadUi("WorldCupCompetitionNItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionItem_ui:initLang()
end

function WorldCupCompetitionItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WorldCupCompetitionItem_ui

