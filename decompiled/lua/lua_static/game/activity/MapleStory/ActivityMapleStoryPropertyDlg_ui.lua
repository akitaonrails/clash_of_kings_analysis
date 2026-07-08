----------------------------
-- Author: Elex
-- Date: 2025-04-27 Sunday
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
local ActivityMapleStoryPropertyDlg_ui = class("ActivityMapleStoryPropertyDlg_ui")

--#ui propertys


--#function
function ActivityMapleStoryPropertyDlg_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryPropertyDlg_ui.new()
	CustomUtility:LoadUi("ActivityMapleStoryPropertyDlg.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityMapleStoryPropertyDlg_ui:initLang()
end

function ActivityMapleStoryPropertyDlg_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryPropertyDlg_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityMapleStoryPropertyDlg_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function ActivityMapleStoryPropertyDlg_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.MapleStory.ActivityMapleStoryPropertyDlgCell", 1, 1, "ActivityMapleStoryPropertyDlgCell")
end

function ActivityMapleStoryPropertyDlg_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityMapleStoryPropertyDlg_ui

