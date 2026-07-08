----------------------------
-- Author: Elex
-- Date: 2026-06-09 Tuesday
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
local newWorldNeuralTile_ui = class("newWorldNeuralTile_ui")

--#ui propertys


--#function
function newWorldNeuralTile_ui:create(owner, viewType, paramTable)
	local ret = newWorldNeuralTile_ui.new()
	CustomUtility:LoadUi("newWorldNeuralTile.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function newWorldNeuralTile_ui:initLang()
end

function newWorldNeuralTile_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function newWorldNeuralTile_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return newWorldNeuralTile_ui

