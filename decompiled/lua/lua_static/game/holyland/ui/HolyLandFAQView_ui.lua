----------------------------
-- Author: Elex
-- Date: 2025-10-20 Monday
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
local HolyLandFAQView_ui = class("HolyLandFAQView_ui")

--#ui propertys


--#function
function HolyLandFAQView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandFAQView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandFAQView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandFAQView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function HolyLandFAQView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandFAQView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandFAQView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function HolyLandFAQView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function HolyLandFAQView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function HolyLandFAQView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function HolyLandFAQView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

return HolyLandFAQView_ui

