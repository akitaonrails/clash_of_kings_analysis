----------------------------
-- Author: Elex
-- Date: 2018-01-08 Monday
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
local AllianceHospitalSoldierCell_ui = class("AllianceHospitalSoldierCell_ui")

--#ui propertys


--#function
function AllianceHospitalSoldierCell_ui:create(owner, viewType)
	local ret = AllianceHospitalSoldierCell_ui.new()
	CustomUtility:DoRes(204, true)
	CustomUtility:LoadUi("AllianceHospitalSoldierCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceHospitalSoldierCell_ui:initLang()
end

function AllianceHospitalSoldierCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceHospitalSoldierCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceHospitalSoldierCell_ui

