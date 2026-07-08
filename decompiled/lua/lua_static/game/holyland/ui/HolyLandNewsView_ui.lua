----------------------------
-- Author: Elex
-- Date: 2025-06-12 Thursday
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
local HolyLandNewsView_ui = class("HolyLandNewsView_ui")

--#ui propertys


--#function
function HolyLandNewsView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandNewsView_ui.new()
	CustomUtility:LoadUi("HolyLandNewsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandNewsView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function HolyLandNewsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandNewsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandNewsView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return HolyLandNewsView_ui

