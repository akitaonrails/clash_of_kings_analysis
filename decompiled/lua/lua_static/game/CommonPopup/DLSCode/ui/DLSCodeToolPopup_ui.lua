----------------------------
-- Author: Elex
-- Date: 2024-11-28 Thursday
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
local DLSCodeToolPopup_ui = class("DLSCodeToolPopup_ui")

--#ui propertys


--#function
function DLSCodeToolPopup_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeToolPopup_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DLSCodeToolPopup.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeToolPopup_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function DLSCodeToolPopup_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeToolPopup_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodeToolPopup_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DLSCodeToolPopup_ui:onConfirmClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmClick", pSender, event)
end

return DLSCodeToolPopup_ui

