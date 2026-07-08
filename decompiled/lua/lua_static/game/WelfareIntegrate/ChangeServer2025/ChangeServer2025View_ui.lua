----------------------------
-- Author: Elex
-- Date: 2026-06-16 Tuesday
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
local ChangeServer2025View_ui = class("ChangeServer2025View_ui")

--#ui propertys


--#function
function ChangeServer2025View_ui:create(owner, viewType, paramTable)
	local ret = ChangeServer2025View_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ChangeServer2025View.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChangeServer2025View_ui:initLang()
	ButtonSmoker:setText(self.m_btnKingdomList, "153558")
	ButtonSmoker:setText(self.m_btnInvitePlayer, "383053")
	ButtonSmoker:setText(self.m_btnInvitedList, "383054")
end

function ChangeServer2025View_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeServer2025View_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChangeServer2025View_ui:onKingdomListClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onKingdomListClick", pSender, event)
end

function ChangeServer2025View_ui:onInvitePlayerClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInvitePlayerClick", pSender, event)
end

function ChangeServer2025View_ui:onInvitedListClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInvitedListClick", pSender, event)
end

function ChangeServer2025View_ui:onInviteListClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInviteListClick", pSender, event)
end

function ChangeServer2025View_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

function ChangeServer2025View_ui:onClickFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFaq", pSender, event)
end

function ChangeServer2025View_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function ChangeServer2025View_ui:onBackRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackRewardButtonClick", pSender, event)
end

return ChangeServer2025View_ui

