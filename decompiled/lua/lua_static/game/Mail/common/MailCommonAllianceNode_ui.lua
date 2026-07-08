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
local MailCommonAllianceNode_ui = class("MailCommonAllianceNode_ui")

--#ui propertys


--#function
function MailCommonAllianceNode_ui:create(owner, viewType, paramTable)
	local ret = MailCommonAllianceNode_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("MailCommonAllianceNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailCommonAllianceNode_ui:initLang()
	LabelSmoker:setText(self.m_powerTxt, "102163")
	ButtonSmoker:setText(self.m_btnRefuse, "103742")
	ButtonSmoker:setText(self.m_btnSendMail, "105048")
end

function MailCommonAllianceNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailCommonAllianceNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailCommonAllianceNode_ui:onClickBtnFlag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFlag", pSender, event)
end

function MailCommonAllianceNode_ui:onClickBtnRefuse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefuse", pSender, event)
end

function MailCommonAllianceNode_ui:onClickBtnSendMail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSendMail", pSender, event)
end

function MailCommonAllianceNode_ui:onClickBtnJoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJoin", pSender, event)
end

return MailCommonAllianceNode_ui

