----------------------------
-- Author: Elex
-- Date: 2025-04-28 Monday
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
local ActivityMapleStoryPropertyDlgCell1_ui = class("ActivityMapleStoryPropertyDlgCell1_ui")

--#ui propertys


--#function
function ActivityMapleStoryPropertyDlgCell1_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryPropertyDlgCell1_ui.new()
	CustomUtility:LoadUi("ActivityMapleStoryPropertyDlgCell1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityMapleStoryPropertyDlgCell1_ui:initLang()
end

function ActivityMapleStoryPropertyDlgCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryPropertyDlgCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityMapleStoryPropertyDlgCell1_ui

