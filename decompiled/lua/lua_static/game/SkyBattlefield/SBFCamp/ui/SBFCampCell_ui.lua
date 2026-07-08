----------------------------
-- Author: Elex
-- Date: 2026-01-04 Sunday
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
local SBFCampCell_ui = class("SBFCampCell_ui")

--#ui propertys


--#function
function SBFCampCell_ui:create(owner, viewType, paramTable)
	local ret = SBFCampCell_ui.new()
	CustomUtility:LoadUi("SBFCampCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampCell_ui:initLang()
end

function SBFCampCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SBFCampCell_ui

