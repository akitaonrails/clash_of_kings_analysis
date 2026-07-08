----------------------------
-- Author: Elex
-- Date: 2026-05-11 Monday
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
local WorldCupCompetitionRecordCell_ui = class("WorldCupCompetitionRecordCell_ui")

--#ui propertys


--#function
function WorldCupCompetitionRecordCell_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionRecordCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WorldCupCompetitionRecordCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionRecordCell_ui:initLang()
end

function WorldCupCompetitionRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCupCompetitionRecordCell_ui:onOpenClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOpenClick", pSender, event)
end

return WorldCupCompetitionRecordCell_ui

