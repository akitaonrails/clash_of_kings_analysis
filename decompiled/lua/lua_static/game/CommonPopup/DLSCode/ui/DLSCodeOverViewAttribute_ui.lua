----------------------------
-- Author: Elex
-- Date: 2026-05-13 Wednesday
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
local DLSCodeOverViewAttribute_ui = class("DLSCodeOverViewAttribute_ui")

--#ui propertys


--#function
function DLSCodeOverViewAttribute_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeOverViewAttribute_ui.new()
	CustomUtility:LoadUi("DLSCodeOverviewAttributes.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeOverViewAttribute_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function DLSCodeOverViewAttribute_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeOverViewAttribute_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodeOverViewAttribute_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return DLSCodeOverViewAttribute_ui

