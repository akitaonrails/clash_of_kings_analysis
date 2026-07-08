----------------------------
-- Author: Elex
-- Date: 2020-03-23 Monday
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
local CivilizationCarnivalCell_ui = class("CivilizationCarnivalCell_ui")

--#ui propertys


--#function
function CivilizationCarnivalCell_ui:create(owner, viewType, paramTable)
	local ret = CivilizationCarnivalCell_ui.new()
	CustomUtility:LoadUi("CivilizationCarnivalCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationCarnivalCell_ui:initLang()
end

function CivilizationCarnivalCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationCarnivalCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CivilizationCarnivalCell_ui

