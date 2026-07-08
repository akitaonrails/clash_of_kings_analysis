----------------------------
-- Author: Elex
-- Date: 2020-06-28 Sunday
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
local MailInviteTeleportNode_ui = class("MailInviteTeleportNode_ui")

--#ui propertys


--#function
function MailInviteTeleportNode_ui:create(owner, viewType, paramTable)
	local ret = MailInviteTeleportNode_ui.new()
	CustomUtility:LoadUi("MailInviteTeleportNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailInviteTeleportNode_ui:initLang()
	ButtonSmoker:setText(self.m_btnRefuse, "103742")
	ButtonSmoker:setText(self.m_btnAccept, "115290")
end

function MailInviteTeleportNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailInviteTeleportNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailInviteTeleportNode_ui:onClickBtnRefuse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefuse", pSender, event)
end

function MailInviteTeleportNode_ui:onClickBtnAccept(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAccept", pSender, event)
end

return MailInviteTeleportNode_ui

