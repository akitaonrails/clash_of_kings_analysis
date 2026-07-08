----------------------------
-- Author: Elex
-- Date: 2025-06-27 Friday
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
local HolyLandSearchView_ui = class("HolyLandSearchView_ui")

--#ui propertys


--#function
function HolyLandSearchView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandSearchView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandSearchView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandSearchView_ui:initLang()
	ButtonSmoker:setText(self.m_pControlButton21, "103658")
end

function HolyLandSearchView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandSearchView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandSearchView_ui:onGoToClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoToClick", pSender, event)
end

return HolyLandSearchView_ui

