----------------------------
-- Author: Elex
-- Date: 2019-05-22 Wednesday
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
local ActivityCalendarCell1_ui = class("ActivityCalendarCell1_ui")

--#ui propertys


--#function
function ActivityCalendarCell1_ui:create(owner, viewType, paramTable)
	local ret = ActivityCalendarCell1_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ActivityCalendarCell1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityCalendarCell1_ui:initLang()
end

function ActivityCalendarCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityCalendarCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityCalendarCell1_ui

