----------------------------
-- Author: Elex
-- Date: 2026-06-17 Wednesday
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
local ChapterTasksView_ui = class("ChapterTasksView_ui")

--#ui propertys


--#function
function ChapterTasksView_ui:create(owner, viewType, paramTable)
	local ret = ChapterTasksView_ui.new()
	CustomUtility:DoRes(1008, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ChapterTasksView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChapterTasksView_ui:initLang()
end

function ChapterTasksView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChapterTasksView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChapterTasksView_ui:onBtnCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnCloseClick", pSender, event)
end

function ChapterTasksView_ui:onBtnGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetRewardClick", pSender, event)
end

function ChapterTasksView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.ChapterTasks.ChapterTasksCell", 1, 1, "ChapterTasksCell")
	TableViewSmoker:createView(self, "m_tableViewRewards", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 6, "FestivalActivitiesRewardCell")
end

function ChapterTasksView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChapterTasksView_ui

