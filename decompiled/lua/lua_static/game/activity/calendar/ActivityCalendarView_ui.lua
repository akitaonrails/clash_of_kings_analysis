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
local ActivityCalendarView_ui = class("ActivityCalendarView_ui")

--#ui propertys


--#function
function ActivityCalendarView_ui:create(owner, viewType, paramTable)
	local ret = ActivityCalendarView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ActivityCalendarView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityCalendarView_ui:initLang()
end

function ActivityCalendarView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityCalendarView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityCalendarView_ui:initTableView()
	TableViewSmoker:createView(self, "m_dateView", "game.activity.calendar.ActivityCalendarCell2", 1, 5, "ActivityCalendarCell2")
end

function ActivityCalendarView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityCalendarView_ui

