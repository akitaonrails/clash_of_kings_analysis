----------------------------
-- Author: Elex
-- Date: 2025-02-24 Monday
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
local ActivityMapleStoryEditAttCell_ui = class("ActivityMapleStoryEditAttCell_ui")

--#ui propertys


--#function
function ActivityMapleStoryEditAttCell_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryEditAttCell_ui.new()
	CustomUtility:LoadUi("ActivityMapleStoryEditAttCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityMapleStoryEditAttCell_ui:initLang()
end

function ActivityMapleStoryEditAttCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryEditAttCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityMapleStoryEditAttCell_ui

