----------------------------
-- Author: Elex
-- Date: 2025-04-25 Friday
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
local HolyLandSelectTips_ui = class("HolyLandSelectTips_ui")

--#ui propertys


--#function
function HolyLandSelectTips_ui:create(owner, viewType, paramTable)
	local ret = HolyLandSelectTips_ui.new()
	CustomUtility:LoadUi("HolyLandSelectTips.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandSelectTips_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function HolyLandSelectTips_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandSelectTips_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandSelectTips_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return HolyLandSelectTips_ui

