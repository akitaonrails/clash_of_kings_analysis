----------------------------
-- Author: Elex
-- Date: 2017-09-07 20:49:21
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
local DailyTaskView_ui = class("DailyTaskView_ui")

--#ui propertys


--#function
function DailyTaskView_ui:create(owner, viewType)
	local ret = DailyTaskView_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("TaskEverydayView_lua.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function DailyTaskView_ui:initLang()
end

function DailyTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DailyTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DailyTaskView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function DailyTaskView_ui:onAward_00ButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAward_00ButtonClick", pSender, event)
end

function DailyTaskView_ui:onGoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoButtonClick", pSender, event)
end

function DailyTaskView_ui:onAward_01ButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAward_01ButtonClick", pSender, event)
end

function DailyTaskView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function DailyTaskView_ui:m_boxButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "m_boxButton1Click", pSender, event)
end

function DailyTaskView_ui:m_boxButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "m_boxButton2Click", pSender, event)
end

function DailyTaskView_ui:m_boxButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "m_boxButton3Click", pSender, event)
end

function DailyTaskView_ui:m_boxButton4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "m_boxButton4Click", pSender, event)
end

function DailyTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_List_00TableView", "game.Tavern.DailyTaskCell", 1, 2, "TaskEverydayViewCell")
	TableViewSmoker:createView(self, "m_List_01TableView", "game.Tavern.DailyTaskCell", 1, 3, "TaskEverydayViewCell")
end

function DailyTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DailyTaskView_ui

