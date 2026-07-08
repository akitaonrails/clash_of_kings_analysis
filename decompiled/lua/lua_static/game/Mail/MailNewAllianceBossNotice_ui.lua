----------------------------
-- Author: Elex
-- Date: 2026-04-17 Friday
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
local MailNewAllianceBossNotice_ui = class("MailNewAllianceBossNotice_ui")

--#ui propertys


--#function
function MailNewAllianceBossNotice_ui:create(owner, viewType, paramTable)
	local ret = MailNewAllianceBossNotice_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("MailNewAllianceBossNotice.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailNewAllianceBossNotice_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF2, "52793303")
end

function MailNewAllianceBossNotice_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailNewAllianceBossNotice_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailNewAllianceBossNotice_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function MailNewAllianceBossNotice_ui:onClickBtnGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGoto", pSender, event)
end

function MailNewAllianceBossNotice_ui:onClickBtnDelete(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDelete", pSender, event)
end

function MailNewAllianceBossNotice_ui:onClickBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLeft", pSender, event)
end

function MailNewAllianceBossNotice_ui:onClickBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRight", pSender, event)
end

return MailNewAllianceBossNotice_ui

