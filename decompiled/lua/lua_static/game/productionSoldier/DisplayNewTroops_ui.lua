----------------------------
-- Author: Elex
-- Date: 2025-07-01 Tuesday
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
local DisplayNewTroops_ui = class("DisplayNewTroops_ui")

--#ui propertys


--#function
function DisplayNewTroops_ui:create(owner, viewType, paramTable)
	local ret = DisplayNewTroops_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DisplayNewTroops.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DisplayNewTroops_ui:initLang()
end

function DisplayNewTroops_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DisplayNewTroops_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DisplayNewTroops_ui

