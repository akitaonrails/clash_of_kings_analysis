----------------------------
-- Author: Elex
-- Date: 2025-03-13 Thursday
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
local ActivityMapleStoryBookCell_ui = class("ActivityMapleStoryBookCell_ui")

--#ui propertys


--#function
function ActivityMapleStoryBookCell_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryBookCell_ui.new()
	CustomUtility:LoadUi("ActivityMapleStoryBookCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityMapleStoryBookCell_ui:initLang()
end

function ActivityMapleStoryBookCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryBookCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityMapleStoryBookCell_ui

