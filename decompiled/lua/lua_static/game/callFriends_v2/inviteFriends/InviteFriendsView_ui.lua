----------------------------
-- Author: Elex
-- Date: 2020-04-29 Wednesday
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
local InviteFriendsView_ui = class("InviteFriendsView_ui")

--#ui propertys


--#function
function InviteFriendsView_ui:create(owner, viewType, paramTable)
	local ret = InviteFriendsView_ui.new()
	CustomUtility:LoadUi("InviteFriendsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function InviteFriendsView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF27, "9700316")
	LabelSmoker:setText(self.m_myCodeTitle, "45005603")
	LabelSmoker:setText(self.m_scoreNumTitle, "45005606")
	LabelSmoker:setText(self.m_inviteNumTitle, "45005607")
	LabelSmoker:setText(self.m_tipsLabel, "45005608")
	LabelSmoker:setText(self.m_totalScoreTitle, "45005609")
	ButtonSmoker:setText(self.m_bindBtn, "105231")
	ButtonSmoker:setText(self.m_inviteBtn, "45005604")
	ButtonSmoker:setText(self.m_shareBtn, "45005605")
end

function InviteFriendsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function InviteFriendsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function InviteFriendsView_ui:onTipsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsButtonClick", pSender, event)
end

function InviteFriendsView_ui:onClickBindBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBindBtn", pSender, event)
end

function InviteFriendsView_ui:onClickCopyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCopyBtn", pSender, event)
end

function InviteFriendsView_ui:onClickInviteBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInviteBtn", pSender, event)
end

function InviteFriendsView_ui:onClickShareBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShareBtn", pSender, event)
end

function InviteFriendsView_ui:initTableView()
	TableViewSmoker:createView(self, "m_invitePlayerTV", "game.callFriends_v2.inviteFriends.InviteFriendsPlayerCell", 1, 8, "InviteFriendsPlayerCell")
end

function InviteFriendsView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return InviteFriendsView_ui

