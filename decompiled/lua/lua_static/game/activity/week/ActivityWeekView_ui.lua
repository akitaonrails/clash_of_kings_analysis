----------------------------
-- Author: Elex
-- Date: 2018-02-07 Wednesday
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
local ActivityWeekView_ui = class("ActivityWeekView_ui")

--#ui propertys


--#function
function ActivityWeekView_ui:create(owner, viewType)
	local ret = ActivityWeekView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("ActivityWeekView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function ActivityWeekView_ui:initLang()
end

function ActivityWeekView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityWeekView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityWeekView_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

function ActivityWeekView_ui:onClickTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab1", pSender, event)
end

function ActivityWeekView_ui:onClickTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab2", pSender, event)
end

function ActivityWeekView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.week.ActivityWeekCell", 1, 2, "ActivityWeekCell")
end

function ActivityWeekView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityWeekView_ui

