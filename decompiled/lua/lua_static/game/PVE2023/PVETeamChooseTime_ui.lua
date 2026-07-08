----------------------------
-- Author: Elex
-- Date: 2024-01-17 Wednesday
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
local PVETeamChooseTime_ui = class("PVETeamChooseTime_ui")

--#ui propertys


--#function
function PVETeamChooseTime_ui:create(owner, viewType, paramTable)
	local ret = PVETeamChooseTime_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVETeamChooseTime.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVETeamChooseTime_ui:initLang()
	LabelSmoker:setText(self.m_assemblyTime, "52630556")
end

function PVETeamChooseTime_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVETeamChooseTime_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVETeamChooseTime_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function PVETeamChooseTime_ui:onChooseTime1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChooseTime1", pSender, event)
end

function PVETeamChooseTime_ui:onChooseTime2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChooseTime2", pSender, event)
end

function PVETeamChooseTime_ui:onChooseTime3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChooseTime3", pSender, event)
end

function PVETeamChooseTime_ui:onChooseTime4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChooseTime4", pSender, event)
end

return PVETeamChooseTime_ui

