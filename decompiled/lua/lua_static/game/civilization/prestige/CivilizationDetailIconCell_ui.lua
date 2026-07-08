----------------------------
-- Author: Elex
-- Date: 2017-07-20 Thursday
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
local CivilizationDetailIconCell_ui = class("CivilizationDetailIconCell_ui")

--#ui propertys


--#function
function CivilizationDetailIconCell_ui:create(owner, viewType)
	local ret = CivilizationDetailIconCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("CivilizationDetailIconCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationDetailIconCell_ui:initLang()
end

function CivilizationDetailIconCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationDetailIconCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CivilizationDetailIconCell_ui

