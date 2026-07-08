----------------------------
-- Author: Elex
-- Date: 2026-03-18 Wednesday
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
local ActivityPowerAddTaskDlgCell_ui = class("ActivityPowerAddTaskDlgCell_ui")

--#ui propertys


--#function
function ActivityPowerAddTaskDlgCell_ui:create(owner, viewType, paramTable)
	local ret = ActivityPowerAddTaskDlgCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActivityPowerAddTaskDlgCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityPowerAddTaskDlgCell_ui:initLang()
end

function ActivityPowerAddTaskDlgCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityPowerAddTaskDlgCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityPowerAddTaskDlgCell_ui:onBtnGoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGoClick", pSender, event)
end

function ActivityPowerAddTaskDlgCell_ui:onBtnLockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLockClick", pSender, event)
end

return ActivityPowerAddTaskDlgCell_ui

