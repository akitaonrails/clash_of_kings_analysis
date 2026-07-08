----------------------------
-- Author: Elex
-- Date: 2020-08-17 Monday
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
local InviteFriendsListView_ui = class("InviteFriendsListView_ui")

--#ui propertys


--#function
function InviteFriendsListView_ui:create(owner, viewType, paramTable)
	local ret = InviteFriendsListView_ui.new()
	CustomUtility:LoadUi("InviteFriendsListView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function InviteFriendsListView_ui:initLang()
	ButtonSmoker:setText(self.m_inviteBtn, "45005604")
end

function InviteFriendsListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function InviteFriendsListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function InviteFriendsListView_ui:onClickInviteBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInviteBtn", pSender, event)
end

return InviteFriendsListView_ui

