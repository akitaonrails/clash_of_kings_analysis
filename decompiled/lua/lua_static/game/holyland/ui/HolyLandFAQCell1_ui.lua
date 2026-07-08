----------------------------
-- Author: Elex
-- Date: 2025-06-03 Tuesday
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
local HolyLandFAQCell1_ui = class("HolyLandFAQCell1_ui")

--#ui propertys


--#function
function HolyLandFAQCell1_ui:create(owner, viewType, paramTable)
	local ret = HolyLandFAQCell1_ui.new()
	CustomUtility:LoadUi("HolyLandFAQCell1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandFAQCell1_ui:initLang()
end

function HolyLandFAQCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandFAQCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandFAQCell1_ui

