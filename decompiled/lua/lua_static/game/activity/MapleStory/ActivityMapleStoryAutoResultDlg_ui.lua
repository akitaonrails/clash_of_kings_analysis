----------------------------
-- Author: Elex
-- Date: 2025-04-27 Sunday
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
local ActivityMapleStoryAutoResultDlg_ui = class("ActivityMapleStoryAutoResultDlg_ui")

--#ui propertys


--#function
function ActivityMapleStoryAutoResultDlg_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryAutoResultDlg_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActivityMapleStoryAutoResultDlg.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityMapleStoryAutoResultDlg_ui:initLang()
end

function ActivityMapleStoryAutoResultDlg_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryAutoResultDlg_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityMapleStoryAutoResultDlg_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function ActivityMapleStoryAutoResultDlg_ui:onBtnStopClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnStopClick", pSender, event)
end

function ActivityMapleStoryAutoResultDlg_ui:onBtnGoOnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGoOnClick", pSender, event)
end

return ActivityMapleStoryAutoResultDlg_ui

