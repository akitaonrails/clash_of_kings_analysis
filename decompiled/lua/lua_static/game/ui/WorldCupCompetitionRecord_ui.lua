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
local WorldCupCompetitionRecord_ui = class("WorldCupCompetitionRecord_ui")

--#ui propertys


--#function
function WorldCupCompetitionRecord_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionRecord_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WorldCupCompetitionRecord.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionRecord_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF44, "53171815")
	LabelSmoker:setText(self.m_pLabelTTF48, "53171816")
	LabelSmoker:setText(self.m_pLabelTTF49, "53171817")
	LabelSmoker:setText(self.m_pLabelTTF50, "53171818")
end

function WorldCupCompetitionRecord_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionRecord_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WorldCupCompetitionRecord_ui

