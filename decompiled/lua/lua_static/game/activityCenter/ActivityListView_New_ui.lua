----------------------------
-- Author: Elex
-- Date: 2017-06-21 17:53:41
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
local ActivityListView_New_ui = class("ActivityListView_New_ui")

--#ui propertys


--#function
function ActivityListView_New_ui:create(owner, viewType)
	local ret = ActivityListView_New_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:LoadUi("ActivityListView_New.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function ActivityListView_New_ui:initLang()
end

function ActivityListView_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityListView_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityListView_New_ui:onLeftButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftButtonClick", pSender, event)
end

function ActivityListView_New_ui:onRightButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightButtonClick", pSender, event)
end

function ActivityListView_New_ui:onTag1ButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTag1ButtonClick", pSender, event)
end

function ActivityListView_New_ui:onTag2ButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTag2ButtonClick", pSender, event)
end

function ActivityListView_New_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function ActivityListView_New_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activityCenter.ActivityListCell_New", 1, 5, "ActivityListCell_New")
end

function ActivityListView_New_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityListView_New_ui

