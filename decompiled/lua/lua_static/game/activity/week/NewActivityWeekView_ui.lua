----------------------------
-- Author: Elex
-- Date: 2020-08-10 Monday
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
local NewActivityWeekView_ui = class("NewActivityWeekView_ui")

--#ui propertys


--#function
function NewActivityWeekView_ui:create(owner, viewType, paramTable)
	local ret = NewActivityWeekView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NewActivityWeekView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewActivityWeekView_ui:initLang()
end

function NewActivityWeekView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewActivityWeekView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewActivityWeekView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function NewActivityWeekView_ui:onClickTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab1", pSender, event)
end

function NewActivityWeekView_ui:onClickTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab2", pSender, event)
end

function NewActivityWeekView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView1", "game.activity.week.ActivityWeekCell", 1, 2, "ActivityWeekCell")
	TableViewSmoker:createView(self, "m_tableView2", "game.activity.week.ActivityWeekCell", 1, 2, "ActivityWeekCell")
end

function NewActivityWeekView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewActivityWeekView_ui

