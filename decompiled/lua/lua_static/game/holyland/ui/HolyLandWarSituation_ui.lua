----------------------------
-- Author: Elex
-- Date: 2025-02-18 Tuesday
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
local HolyLandWarSituation_ui = class("HolyLandWarSituation_ui")

--#ui propertys


--#function
function HolyLandWarSituation_ui:create(owner, viewType, paramTable)
	local ret = HolyLandWarSituation_ui.new()
	CustomUtility:LoadUi("HolyLandWarSituation.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandWarSituation_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function HolyLandWarSituation_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandWarSituation_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandWarSituation_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return HolyLandWarSituation_ui

