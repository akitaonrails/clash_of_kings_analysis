----------------------------
-- Author: Elex
-- Date: 2026-03-12 Thursday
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
local ActivityPowerAddCell_ui = class("ActivityPowerAddCell_ui")

--#ui propertys


--#function
function ActivityPowerAddCell_ui:create(owner, viewType, paramTable)
	local ret = ActivityPowerAddCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActivityPowerAddCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityPowerAddCell_ui:initLang()
end

function ActivityPowerAddCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityPowerAddCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityPowerAddCell_ui:onBtnGoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGoClick", pSender, event)
end

function ActivityPowerAddCell_ui:onBtnGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetRewardClick", pSender, event)
end

function ActivityPowerAddCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function ActivityPowerAddCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityPowerAddCell_ui

