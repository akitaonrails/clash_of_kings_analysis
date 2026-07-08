----------------------------
-- Author: Elex
-- Date: 2019-03-01 Friday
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
local FesActInviteNewPlayerRewardCell_ui = class("FesActInviteNewPlayerRewardCell_ui")

--#ui propertys


--#function
function FesActInviteNewPlayerRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FesActInviteNewPlayerRewardCell_ui.new()
	CustomUtility:LoadUi("FesActInviteNewPlayerRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FesActInviteNewPlayerRewardCell_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9700326")
end

function FesActInviteNewPlayerRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FesActInviteNewPlayerRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FesActInviteNewPlayerRewardCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 7, "FestivalActivitiesRewardCell")
end

function FesActInviteNewPlayerRewardCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FesActInviteNewPlayerRewardCell_ui

