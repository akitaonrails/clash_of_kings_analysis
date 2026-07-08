----------------------------
-- Author: Elex
-- Date: 2020-05-09 Saturday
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
local InviteGetRewardListView_ui = class("InviteGetRewardListView_ui")

--#ui propertys


--#function
function InviteGetRewardListView_ui:create(owner, viewType, paramTable)
	local ret = InviteGetRewardListView_ui.new()
	CustomUtility:LoadUi("InviteGetRewardListView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function InviteGetRewardListView_ui:initLang()
	LabelSmoker:setText(self.m_tipsLabel, "45005634")
	ButtonSmoker:setText(self.m_jumpBindBtn, "105075")
	ButtonSmoker:setText(self.m_jumpBtn, "45005631")
end

function InviteGetRewardListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function InviteGetRewardListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function InviteGetRewardListView_ui:onClickJumpBindBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJumpBindBtn", pSender, event)
end

function InviteGetRewardListView_ui:onClickJumpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJumpBtn", pSender, event)
end

function InviteGetRewardListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_invitePlayerTV", "game.callFriends_v2.inviteGetReward.InviteGetRewardCell", 1, 8, "InviteGetRewardCell")
end

function InviteGetRewardListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return InviteGetRewardListView_ui

