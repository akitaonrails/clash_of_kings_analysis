----------------------------
-- Author: Elex
-- Date: 2019-03-07 Thursday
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
local FesActInviteNewPlayerMissionCell_ui = class("FesActInviteNewPlayerMissionCell_ui")

--#ui propertys


--#function
function FesActInviteNewPlayerMissionCell_ui:create(owner, viewType, paramTable)
	local ret = FesActInviteNewPlayerMissionCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("FesActInviteNewPlayerMissionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FesActInviteNewPlayerMissionCell_ui:initLang()
end

function FesActInviteNewPlayerMissionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FesActInviteNewPlayerMissionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FesActInviteNewPlayerMissionCell_ui:onClickGetBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBtn", pSender, event)
end

function FesActInviteNewPlayerMissionCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 7, "FestivalActivitiesRewardCell")
end

function FesActInviteNewPlayerMissionCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FesActInviteNewPlayerMissionCell_ui

