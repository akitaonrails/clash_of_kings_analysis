----------------------------
-- Author: Elex
-- Date: 2017-07-05 Wednesday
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
local CivilizationPrestigeBuffCell_ui = class("CivilizationPrestigeBuffCell_ui")

--#ui propertys


--#function
function CivilizationPrestigeBuffCell_ui:create(owner, viewType)
	local ret = CivilizationPrestigeBuffCell_ui.new()
	CustomUtility:LoadUi("CivilizationPrestigeBuffCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationPrestigeBuffCell_ui:initLang()
end

function CivilizationPrestigeBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationPrestigeBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CivilizationPrestigeBuffCell_ui

