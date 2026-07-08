----------------------------
-- Author: Elex
-- Date: 2024-11-21 Thursday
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
local DLSCodePopup_ui = class("DLSCodePopup_ui")

--#ui propertys


--#function
function DLSCodePopup_ui:create(owner, viewType, paramTable)
	local ret = DLSCodePopup_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DLSCodePopup.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodePopup_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function DLSCodePopup_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodePopup_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodePopup_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DLSCodePopup_ui:onConfirmClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmClick", pSender, event)
end

function DLSCodePopup_ui:onDumpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDumpClick", pSender, event)
end

return DLSCodePopup_ui

