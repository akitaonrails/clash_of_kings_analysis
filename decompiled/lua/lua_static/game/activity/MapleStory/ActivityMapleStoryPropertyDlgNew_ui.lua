----------------------------
-- Author: Elex
-- Date: 2025-04-28 Monday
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
local ActivityMapleStoryPropertyDlgNew_ui = class("ActivityMapleStoryPropertyDlgNew_ui")

--#ui propertys


--#function
function ActivityMapleStoryPropertyDlgNew_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryPropertyDlgNew_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActivityMapleStoryPropertyDlgNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityMapleStoryPropertyDlgNew_ui:initLang()
end

function ActivityMapleStoryPropertyDlgNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryPropertyDlgNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityMapleStoryPropertyDlgNew_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function ActivityMapleStoryPropertyDlgNew_ui:onBtnTab1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTab1Click", pSender, event)
end

function ActivityMapleStoryPropertyDlgNew_ui:onBtnTab2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTab2Click", pSender, event)
end

function ActivityMapleStoryPropertyDlgNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView2", "game.activity.MapleStory.ActivityMapleStoryPropertyDlgCell", 1, 2, "ActivityMapleStoryPropertyDlgCell")
	TableViewSmoker:createView(self, "m_tableView1", "game.activity.MapleStory.ActivityMapleStoryPropertyDlgCell", 1, 2, "ActivityMapleStoryPropertyDlgCell")
	TableViewSmoker:createView(self, "m_tableView3", "game.activity.MapleStory.ActivityMapleStoryPropertyDlgCell1", 1, 5, "ActivityMapleStoryPropertyDlgCell1")
end

function ActivityMapleStoryPropertyDlgNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityMapleStoryPropertyDlgNew_ui

