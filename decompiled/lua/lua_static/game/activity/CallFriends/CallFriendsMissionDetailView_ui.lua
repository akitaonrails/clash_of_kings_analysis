----------------------------
-- Author: Elex
-- Date: 2019-03-12 Tuesday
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
local CallFriendsMissionDetailView_ui = class("CallFriendsMissionDetailView_ui")

--#ui propertys


--#function
function CallFriendsMissionDetailView_ui:create(owner, viewType, paramTable)
	local ret = CallFriendsMissionDetailView_ui.new()
	CustomUtility:LoadUi("CallFriendsMissionDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CallFriendsMissionDetailView_ui:initLang()
end

function CallFriendsMissionDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CallFriendsMissionDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CallFriendsMissionDetailView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function CallFriendsMissionDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.CallFriends.CallFriendsMissionDetailCell", 1, 8, "CallFriendsMissionDetailCell")
	TableViewSmoker:createView(self, "m_rewardList", "game.activity.CallFriends.CallFriendsRewardCell", 0, 5, "CallFriendsRewardCell")
end

function CallFriendsMissionDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CallFriendsMissionDetailView_ui

