----------------------------
-- Author: Elex
-- Date: 2020-06-11 Thursday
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
local AssociationPhoneZoneCell_ui = class("AssociationPhoneZoneCell_ui")

--#ui propertys


--#function
function AssociationPhoneZoneCell_ui:create(owner, viewType, paramTable)
	local ret = AssociationPhoneZoneCell_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:LoadUi("AssociationPhoneZoneCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AssociationPhoneZoneCell_ui:initLang()
end

function AssociationPhoneZoneCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AssociationPhoneZoneCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AssociationPhoneZoneCell_ui

