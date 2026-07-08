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
local DLSCodeOverViewTotalAttribute_ui = class("DLSCodeOverViewTotalAttribute_ui")

--#ui propertys


--#function
function DLSCodeOverViewTotalAttribute_ui:create(owner, viewType, paramTable)
	local ret = DLSCodeOverViewTotalAttribute_ui.new()
	CustomUtility:LoadUi("DLSCodeOverviewTotalAttributes.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DLSCodeOverViewTotalAttribute_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
	LabelSmoker:setText(self.m_pLabelTTF17, "4502019")
	LabelSmoker:setText(self.m_pLabelTTF18, "190006")
end

function DLSCodeOverViewTotalAttribute_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DLSCodeOverViewTotalAttribute_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DLSCodeOverViewTotalAttribute_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return DLSCodeOverViewTotalAttribute_ui

