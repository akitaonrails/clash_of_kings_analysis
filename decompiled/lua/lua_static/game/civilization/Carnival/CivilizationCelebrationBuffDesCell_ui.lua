----------------------------
-- Author: Elex
-- Date: 2020-03-24 Tuesday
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
local CivilizationCelebrationBuffDesCell_ui = class("CivilizationCelebrationBuffDesCell_ui")

--#ui propertys


--#function
function CivilizationCelebrationBuffDesCell_ui:create(owner, viewType, paramTable)
	local ret = CivilizationCelebrationBuffDesCell_ui.new()
	CustomUtility:LoadUi("CivilizationCelebrationBuffDesCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationCelebrationBuffDesCell_ui:initLang()
end

function CivilizationCelebrationBuffDesCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationCelebrationBuffDesCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CivilizationCelebrationBuffDesCell_ui

