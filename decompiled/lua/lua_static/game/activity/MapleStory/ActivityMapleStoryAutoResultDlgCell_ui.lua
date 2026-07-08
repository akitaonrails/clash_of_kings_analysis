----------------------------
-- Author: Elex
-- Date: 2025-04-22 Tuesday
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
local ActivityMapleStoryAutoResultDlgCell_ui = class("ActivityMapleStoryAutoResultDlgCell_ui")

--#ui propertys


--#function
function ActivityMapleStoryAutoResultDlgCell_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryAutoResultDlgCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActivityMapleStoryAutoResultDlgCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityMapleStoryAutoResultDlgCell_ui:initLang()
end

function ActivityMapleStoryAutoResultDlgCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryAutoResultDlgCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityMapleStoryAutoResultDlgCell_ui

