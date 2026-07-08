----------------------------
-- Author: Elex
-- Date: 2026-01-23 Friday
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
local SBFSwitchCampCell_ui = class("SBFSwitchCampCell_ui")

--#ui propertys


--#function
function SBFSwitchCampCell_ui:create(owner, viewType, paramTable)
	local ret = SBFSwitchCampCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFSwitchCampCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFSwitchCampCell_ui:initLang()
end

function SBFSwitchCampCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFSwitchCampCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SBFSwitchCampCell_ui

