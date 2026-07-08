----------------------------
-- Author: Elex
-- Date: 2024-01-30 Tuesday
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
local RewardRoomLockDesView_ui = class("RewardRoomLockDesView_ui")

--#ui propertys


--#function
function RewardRoomLockDesView_ui:create(owner, viewType, paramTable)
	local ret = RewardRoomLockDesView_ui.new()
	CustomUtility:LoadUi("RewardRoomLockDesView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RewardRoomLockDesView_ui:initLang()
end

function RewardRoomLockDesView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RewardRoomLockDesView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RewardRoomLockDesView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardList", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 6, "FestivalActivitiesRewardCell")
end

function RewardRoomLockDesView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RewardRoomLockDesView_ui

