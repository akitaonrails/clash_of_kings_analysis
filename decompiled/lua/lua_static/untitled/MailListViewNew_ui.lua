----------------------------
-- Author: Elex
-- Date: 2025-08-28 Thursday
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
local MailListViewNew_ui = class("MailListViewNew_ui")

--#ui propertys


--#function
function MailListViewNew_ui:create(owner, viewType, paramTable)
	local ret = MailListViewNew_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("MailListViewNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MailListViewNew_ui:initLang()
end

function MailListViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailListViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailListViewNew_ui:onQuickReceive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onQuickReceive", pSender, event)
end

function MailListViewNew_ui:onRewardAllBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardAllBtnClick", pSender, event)
end

function MailListViewNew_ui:onSelectUnreadClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectUnreadClick", pSender, event)
end

function MailListViewNew_ui:onDelete(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDelete", pSender, event)
end

function MailListViewNew_ui:onDelete(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDelete", pSender, event)
end

function MailListViewNew_ui:onSelectUnreadClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectUnreadClick", pSender, event)
end

function MailListViewNew_ui:onCancleBtnNewClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancleBtnNewClick", pSender, event)
end

function MailListViewNew_ui:onClickMailTypeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMailTypeBtn", pSender, event)
end

function MailListViewNew_ui:onClickFightMailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFightMailBtn", pSender, event)
end

function MailListViewNew_ui:onClickDetectMailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetectMailBtn", pSender, event)
end

function MailListViewNew_ui:onClickOtherMailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOtherMailBtn", pSender, event)
end

function MailListViewNew_ui:onClickSavedMailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSavedMailBtn", pSender, event)
end

function MailListViewNew_ui:onClickAllMailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllMailBtn", pSender, event)
end

function MailListViewNew_ui:onSelectLimitClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectLimitClick", pSender, event)
end

function MailListViewNew_ui:onDelMailOPClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDelMailOPClick", pSender, event)
end

function MailListViewNew_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function MailListViewNew_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

return MailListViewNew_ui

