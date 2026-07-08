----------------------------
-- Author: Elex
-- Date: 2025-05-07 Wednesday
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
local ActivityMapleStoryJingTongCell_ui = class("ActivityMapleStoryJingTongCell_ui")

--#ui propertys


--#function
function ActivityMapleStoryJingTongCell_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryJingTongCell_ui.new()
	CustomUtility:LoadUi("ActivityMapleStoryJingTongCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityMapleStoryJingTongCell_ui:initLang()
end

function ActivityMapleStoryJingTongCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryJingTongCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityMapleStoryJingTongCell_ui

