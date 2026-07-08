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
local ActivityMapleStoryMainPropertyCell_ui = class("ActivityMapleStoryMainPropertyCell_ui")

--#ui propertys


--#function
function ActivityMapleStoryMainPropertyCell_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryMainPropertyCell_ui.new()
	CustomUtility:LoadUi("ActivityMapleStoryMainPropertyCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityMapleStoryMainPropertyCell_ui:initLang()
end

function ActivityMapleStoryMainPropertyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryMainPropertyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityMapleStoryMainPropertyCell_ui

