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
local MailCommonView_ui = class("MailCommonView_ui")

--#ui propertys


--#function
function MailCommonView_ui:create(owner, viewType, paramTable)
	local ret = MailCommonView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("MailCommonView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailCommonView_ui:initLang()
end

function MailCommonView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailCommonView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailCommonView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function MailCommonView_ui:onClickBtnDelete(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDelete", pSender, event)
end

function MailCommonView_ui:onClickBtnDrawCode(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDrawCode", pSender, event)
end

function MailCommonView_ui:onClickBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLeft", pSender, event)
end

function MailCommonView_ui:onClickBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRight", pSender, event)
end

return MailCommonView_ui

