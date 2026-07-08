----------------------------
-- Author: Elex
-- Date: 2026-04-17 Friday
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
local PowerFlyGreen_ui = class("PowerFlyGreen_ui")

--#ui propertys


--#function
function PowerFlyGreen_ui:create(owner, viewType, paramTable)
	local ret = PowerFlyGreen_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PowerFlyGreen.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PowerFlyGreen_ui:initLang()
end

function PowerFlyGreen_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PowerFlyGreen_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PowerFlyGreen_ui

