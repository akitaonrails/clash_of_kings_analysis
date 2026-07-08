----------------------------
-- Author: Elex
-- Date: 2025-08-20 Wednesday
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
local HolyLandSelectFlag_ui = class("HolyLandSelectFlag_ui")

--#ui propertys


--#function
function HolyLandSelectFlag_ui:create(owner, viewType, paramTable)
	local ret = HolyLandSelectFlag_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandSelectFlag.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandSelectFlag_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function HolyLandSelectFlag_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandSelectFlag_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandSelectFlag_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function HolyLandSelectFlag_ui:onConfirmClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmClicked", pSender, event)
end

return HolyLandSelectFlag_ui

