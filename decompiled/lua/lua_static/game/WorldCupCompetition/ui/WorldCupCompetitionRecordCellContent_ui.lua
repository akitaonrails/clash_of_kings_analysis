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
local WorldCupCompetitionRecordCellContent_ui = class("WorldCupCompetitionRecordCellContent_ui")

--#ui propertys


--#function
function WorldCupCompetitionRecordCellContent_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionRecordCellContent_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WorldCupCompetitionRecordCellContent.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionRecordCellContent_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF53, "53171822")
	LabelSmoker:setText(self.m_pLabelTTF54, "682086")
end

function WorldCupCompetitionRecordCellContent_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionRecordCellContent_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WorldCupCompetitionRecordCellContent_ui

