----------------------------
-- Author: Elex
-- Date: 2017-06-29 14:26:26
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
local CivilizationDetailCell_ui = class("CivilizationDetailCell_ui")

--#ui propertys


--#function
function CivilizationDetailCell_ui:create(owner, viewType)
	local ret = CivilizationDetailCell_ui.new()
	CustomUtility:LoadUi("CivilizationDetailCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationDetailCell_ui:initLang()
end

function CivilizationDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CivilizationDetailCell_ui

