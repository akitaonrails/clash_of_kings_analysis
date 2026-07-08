----------------------------
-- Author: Elex
-- Date: 2025-10-29 Wednesday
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
local HolyLandFAQCell2_ui = class("HolyLandFAQCell2_ui")

--#ui propertys


--#function
function HolyLandFAQCell2_ui:create(owner, viewType, paramTable)
	local ret = HolyLandFAQCell2_ui.new()
	CustomUtility:LoadUi("HolyLandFAQCell2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandFAQCell2_ui:initLang()
end

function HolyLandFAQCell2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandFAQCell2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandFAQCell2_ui

