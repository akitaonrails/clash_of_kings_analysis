----------------------------
-- Author: Elex
-- Date: 2017-05-16 19:35:50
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
local DailyTaskInfoView_ui = class("DailyTaskInfoView_ui")

--#ui propertys


--#function
function DailyTaskInfoView_ui:create(owner, viewType)
	local ret = DailyTaskInfoView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("TaskEverydayInfoView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function DailyTaskInfoView_ui:initLang()
end

function DailyTaskInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DailyTaskInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DailyTaskInfoView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function DailyTaskInfoView_ui:onAwardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAwardButtonClick", pSender, event)
end

function DailyTaskInfoView_ui:onDispatchButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDispatchButtonClick", pSender, event)
end

function DailyTaskInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_ListTableView", "game.Tavern.DailyTaskInfoCell", 1, 5, "TaskEverydayInfoViewCell")
end

function DailyTaskInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DailyTaskInfoView_ui

