----------------------------
-- Author: Elex
-- Date: 2019-05-23 Thursday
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
local ActivityCalendarCell2_ui = class("ActivityCalendarCell2_ui")

--#ui propertys


--#function
function ActivityCalendarCell2_ui:create(owner, viewType, paramTable)
	local ret = ActivityCalendarCell2_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ActivityCalendarCell2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityCalendarCell2_ui:initLang()
end

function ActivityCalendarCell2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityCalendarCell2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ActivityCalendarCell2_ui

