----------------------------
-- Author: Elex
-- Date: 2026-05-14 Thursday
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
local WorldCupCompetitionPre_ui = class("WorldCupCompetitionPre_ui")

--#ui propertys


--#function
function WorldCupCompetitionPre_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionPre_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WorldCupCompetitionPre.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionPre_ui:initLang()
end

function WorldCupCompetitionPre_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionPre_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WorldCupCompetitionPre_ui

