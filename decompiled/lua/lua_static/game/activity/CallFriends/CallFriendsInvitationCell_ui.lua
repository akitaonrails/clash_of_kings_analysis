----------------------------
-- Author: Elex
-- Date: 2019-03-06 Wednesday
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
local CallFriendsInvitationCell_ui = class("CallFriendsInvitationCell_ui")

--#ui propertys


--#function
function CallFriendsInvitationCell_ui:create(owner, viewType, paramTable)
	local ret = CallFriendsInvitationCell_ui.new()
	CustomUtility:LoadUi("CallFriendsInvitationCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CallFriendsInvitationCell_ui:initLang()
end

function CallFriendsInvitationCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CallFriendsInvitationCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CallFriendsInvitationCell_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function CallFriendsInvitationCell_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function CallFriendsInvitationCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardList", "game.activity.CallFriends.CallFriendsRewardCell", 0, 8, "CallFriendsRewardCell")
end

function CallFriendsInvitationCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CallFriendsInvitationCell_ui

