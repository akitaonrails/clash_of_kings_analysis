----------------------------
-- Author: Elex
-- Date: 2026-06-01 Monday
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
local WorldCupCompetitionResult_ui = class("WorldCupCompetitionResult_ui")

--#ui propertys


--#function
function WorldCupCompetitionResult_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionResult_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WorldCupCompetitionResult.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionResult_ui:initLang()
	LabelSmoker:setText(self.m_pTitleLabel, "53171903")
	LabelSmoker:setText(self.m_pLabelTTF32, "102139")
	LabelSmoker:setText(self.m_pLabelTTF40, "53171904")
	LabelSmoker:setText(self.m_pLabelTTF33, "53171829")
end

function WorldCupCompetitionResult_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionResult_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCupCompetitionResult_ui:onCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancel", pSender, event)
end

function WorldCupCompetitionResult_ui:onRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightClick", pSender, event)
end

function WorldCupCompetitionResult_ui:onLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftClick", pSender, event)
end

return WorldCupCompetitionResult_ui

