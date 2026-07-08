----------------------------
-- Author: Elex
-- Date: 2022-07-14 Thursday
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
local UserLockedView_ui = class("UserLockedView_ui")

--#ui propertys


--#function
function UserLockedView_ui:create(owner, viewType, paramTable)
	local ret = UserLockedView_ui.new()
	CustomUtility:LoadUi("UserLockedView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function UserLockedView_ui:initLang()
	ButtonSmoker:setText(self.m_accountBtn, "105282")
end

function UserLockedView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function UserLockedView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function UserLockedView_ui:onProtectBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onProtectBtnClick", pSender, event)
end

function UserLockedView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

function UserLockedView_ui:onGmBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGmBtnClick", pSender, event)
end

function UserLockedView_ui:onAccountBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAccountBtnClick", pSender, event)
end

return UserLockedView_ui

