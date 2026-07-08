----------------------------
-- Author: Elex
-- Date: 2022-02-11 Friday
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
local RoleMilitaryCapabilityCell_ui = class("RoleMilitaryCapabilityCell_ui")

--#ui propertys


--#function
function RoleMilitaryCapabilityCell_ui:create(owner, viewType, paramTable)
	local ret = RoleMilitaryCapabilityCell_ui.new()
	CustomUtility:LoadUi("RoleMilitaryCapabilityCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoleMilitaryCapabilityCell_ui:initLang()
end

function RoleMilitaryCapabilityCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoleMilitaryCapabilityCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RoleMilitaryCapabilityCell_ui

