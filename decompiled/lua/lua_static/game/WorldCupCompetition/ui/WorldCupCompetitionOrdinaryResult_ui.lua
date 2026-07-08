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
local WorldCupCompetitionOrdinaryResult_ui = class("WorldCupCompetitionOrdinaryResult_ui")

--#ui propertys


--#function
function WorldCupCompetitionOrdinaryResult_ui:create(owner, viewType, paramTable)
	local ret = WorldCupCompetitionOrdinaryResult_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WorldCupCompetitionOrdinaryResult.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupCompetitionOrdinaryResult_ui:initLang()
	LabelSmoker:setText(self.m_pTitleLabel, "53171821")
	LabelSmoker:setText(self.m_pLabelTTF32, "102139")
	LabelSmoker:setText(self.m_pTitleLabel, "53171903")
	LabelSmoker:setText(self.m_pLabelTTF36, "53171904")
	LabelSmoker:setText(self.m_pLabelTTF33, "53171829")
end

function WorldCupCompetitionOrdinaryResult_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupCompetitionOrdinaryResult_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCupCompetitionOrdinaryResult_ui:onCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancel", pSender, event)
end

function WorldCupCompetitionOrdinaryResult_ui:onRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightClick", pSender, event)
end

function WorldCupCompetitionOrdinaryResult_ui:onLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftClick", pSender, event)
end

return WorldCupCompetitionOrdinaryResult_ui

