----------------------------
-- Author: Elex
-- Date: 2017-08-11 Friday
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
local CivilizationDetailEarningsCell_ui = class("CivilizationDetailEarningsCell_ui")

--#ui propertys


--#function
function CivilizationDetailEarningsCell_ui:create(owner, viewType)
	local ret = CivilizationDetailEarningsCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("CivilizationDetailEarningsCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationDetailEarningsCell_ui:initLang()
end

function CivilizationDetailEarningsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationDetailEarningsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CivilizationDetailEarningsCell_ui

