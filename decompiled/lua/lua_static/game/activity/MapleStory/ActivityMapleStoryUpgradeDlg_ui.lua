----------------------------
-- Author: Elex
-- Date: 2025-05-08 Thursday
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
local ActivityMapleStoryUpgradeDlg_ui = class("ActivityMapleStoryUpgradeDlg_ui")

--#ui propertys


--#function
function ActivityMapleStoryUpgradeDlg_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryUpgradeDlg_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActivityMapleStoryUpgradeDlg.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityMapleStoryUpgradeDlg_ui:initLang()
	LabelSmoker:setText(self.m_pLabelLevelMax, "169843")
end

function ActivityMapleStoryUpgradeDlg_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryUpgradeDlg_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityMapleStoryUpgradeDlg_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function ActivityMapleStoryUpgradeDlg_ui:onBtnUpgradeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnUpgradeClick", pSender, event)
end

function ActivityMapleStoryUpgradeDlg_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.MapleStory.ActivityMapleStoryUpgradeCell", 1, 3, "ActivityMapleStoryUpgradeCell")
end

function ActivityMapleStoryUpgradeDlg_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityMapleStoryUpgradeDlg_ui

