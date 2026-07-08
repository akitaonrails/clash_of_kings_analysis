----------------------------
-- Author: Elex
-- Date: 2019-07-01 Monday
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
local FestivalActivitiesOnlineRewardNode_ui = class("FestivalActivitiesOnlineRewardNode_ui")

--#ui propertys


--#function
function FestivalActivitiesOnlineRewardNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesOnlineRewardNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesOnlineRewardNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesOnlineRewardNode_ui:initLang()
end

function FestivalActivitiesOnlineRewardNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesOnlineRewardNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesOnlineRewardNode_ui:onClickReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReset", pSender, event)
end

function FestivalActivitiesOnlineRewardNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.FestivalActivitiesOnlineRewardCell", 1, 5, "FestivalActivitiesOnlineRewardCell")
end

function FestivalActivitiesOnlineRewardNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesOnlineRewardNode_ui

