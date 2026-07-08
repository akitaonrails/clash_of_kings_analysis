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
local CallFriendsPopupView_ui = class("CallFriendsPopupView_ui")

--#ui propertys


--#function
function CallFriendsPopupView_ui:create(owner, viewType, paramTable)
	local ret = CallFriendsPopupView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CallFriendsPopupView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CallFriendsPopupView_ui:initLang()
end

function CallFriendsPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CallFriendsPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CallFriendsPopupView_ui:onTabBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabBtn1Click", pSender, event)
end

function CallFriendsPopupView_ui:onTabBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabBtn2Click", pSender, event)
end

function CallFriendsPopupView_ui:onTabBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabBtn3Click", pSender, event)
end

function CallFriendsPopupView_ui:onClickInvitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInvitBtn", pSender, event)
end

function CallFriendsPopupView_ui:initTableView()
	TableViewSmoker:createView(self, "m_invitationTaskList", "game.activity.CallFriends.CallFriendsInvitationCell", 1, 4, "CallFriendsInvitationCell")
	TableViewSmoker:createView(self, "m_missionRewardList", "game.activity.CallFriends.CallFriendsMissionCell", 1, 10, "CallFriendsMissionCell")
end

function CallFriendsPopupView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CallFriendsPopupView_ui

