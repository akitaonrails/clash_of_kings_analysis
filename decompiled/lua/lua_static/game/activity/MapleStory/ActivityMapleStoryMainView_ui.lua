----------------------------
-- Author: Elex
-- Date: 2025-02-24 Monday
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
local ActivityMapleStoryMainView_ui = class("ActivityMapleStoryMainView_ui")

--#ui propertys


--#function
function ActivityMapleStoryMainView_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryMainView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActivityMapleStoryMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityMapleStoryMainView_ui:initLang()
end

function ActivityMapleStoryMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityMapleStoryMainView_ui:onBtnHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnHelpClick", pSender, event)
end

function ActivityMapleStoryMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView1", "game.activity.MapleStory.ActivityMapleStoryDaoCell", 1, 4, "ActivityMapleStoryDaoCell")
	TableViewSmoker:createView(self, "m_tableView2", "game.activity.MapleStory.ActivityMapleStoryMainPropertyCell", 1, 4, "ActivityMapleStoryMainPropertyCell")
end

function ActivityMapleStoryMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityMapleStoryMainView_ui

