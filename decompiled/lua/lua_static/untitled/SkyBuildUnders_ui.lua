----------------------------
-- Author: Elex
-- Date: 2026-01-14 Wednesday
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
local SkyBuildUnders_ui = class("SkyBuildUnders_ui")

--#ui propertys


--#function
function SkyBuildUnders_ui:create(owner, viewType, paramTable)
	local ret = SkyBuildUnders_ui.new()
	CustomUtility:LoadUi("SkyBuildUnders.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyBuildUnders_ui:initLang()
end

function SkyBuildUnders_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyBuildUnders_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyBuildUnders_ui

