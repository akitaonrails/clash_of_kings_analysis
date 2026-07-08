----------------------------
-- Author: Elex
-- Date: 2024-11-26 Tuesday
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
local DLSCodeAttributePopup_ui = class("DLSCodeAttributePopup_ui")

--#ui propertys


--#function
function DLSCodeAttributePopup_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeAttributePopup_ui.new()
	CustomUtility:LoadUi("DLSCodeAttributePopup.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeAttributePopup_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function DLSCodeAttributePopup_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeAttributePopup_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodeAttributePopup_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return DLSCodeAttributePopup_ui

