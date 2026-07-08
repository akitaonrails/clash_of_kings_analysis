----------------------------
-- Author: Elex
-- Date: 2019-02-27 Wednesday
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
local CallFriendsPointReward_ui = class("CallFriendsPointReward_ui")

--#ui propertys


--#function
function CallFriendsPointReward_ui:create(owner, viewType, paramTable)
	local ret = CallFriendsPointReward_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("CallFriendsPointReward.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CallFriendsPointReward_ui:initLang()
end

function CallFriendsPointReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CallFriendsPointReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CallFriendsPointReward_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function CallFriendsPointReward_ui:onClickInvitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInvitBtn", pSender, event)
end

function CallFriendsPointReward_ui:initTableView()
	TableViewSmoker:createView(self, "m_pointList", "game.activity.CallFriends.CallFriendsPointRewardListCell", 1, 10, "CallFriendsPointRewardListCell")
end

function CallFriendsPointReward_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CallFriendsPointReward_ui

