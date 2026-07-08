----------------------------
-- Author: Elex
-- Date: 2020-05-26 Tuesday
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
local CiviMiracleDefenceMissionCell_ui = class("CiviMiracleDefenceMissionCell_ui")

--#ui propertys


--#function
function CiviMiracleDefenceMissionCell_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceMissionCell_ui.new()
	CustomUtility:LoadUi("CiviMiracleDefenceMissionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleDefenceMissionCell_ui:initLang()
end

function CiviMiracleDefenceMissionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceMissionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CiviMiracleDefenceMissionCell_ui

