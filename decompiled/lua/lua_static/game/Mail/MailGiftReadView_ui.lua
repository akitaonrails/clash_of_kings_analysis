----------------------------
-- Author: Elex
-- Date: 2024-06-21 Friday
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
local MailGiftReadView_ui = class("MailGiftReadView_ui")

--#ui propertys


--#function
function MailGiftReadView_ui:create(owner, viewType, paramTable)
	local ret = MailGiftReadView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("MailGiftReadView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailGiftReadView_ui:initLang()
end

function MailGiftReadView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailGiftReadView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailGiftReadView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function MailGiftReadView_ui:onDeleteClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDeleteClick", pSender, event)
end

function MailGiftReadView_ui:onShareClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShareClick", pSender, event)
end

function MailGiftReadView_ui:onAddSaveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddSaveClick", pSender, event)
end

function MailGiftReadView_ui:onClickBtnDrawCode(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDrawCode", pSender, event)
end

function MailGiftReadView_ui:onClickBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLeft", pSender, event)
end

function MailGiftReadView_ui:onClickBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRight", pSender, event)
end

return MailGiftReadView_ui

