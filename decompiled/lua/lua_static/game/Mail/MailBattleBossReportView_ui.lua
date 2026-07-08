----------------------------
-- Author: Elex
-- Date: 2026-04-27 Monday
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
local MailBattleBossReportView_ui = class("MailBattleBossReportView_ui")

--#ui propertys


--#function
function MailBattleBossReportView_ui:create(owner, viewType, paramTable)
	local ret = MailBattleBossReportView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("MailBattleBossReportView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailBattleBossReportView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF2, "52793252")
end

function MailBattleBossReportView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleBossReportView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailBattleBossReportView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function MailBattleBossReportView_ui:onClickBtnGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGoto", pSender, event)
end

function MailBattleBossReportView_ui:onClickBtnDelete(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDelete", pSender, event)
end

function MailBattleBossReportView_ui:onClickBtnDrawCode(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDrawCode", pSender, event)
end

function MailBattleBossReportView_ui:onClickBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLeft", pSender, event)
end

function MailBattleBossReportView_ui:onClickBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRight", pSender, event)
end

return MailBattleBossReportView_ui

