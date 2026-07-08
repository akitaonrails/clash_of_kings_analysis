----------------------------
-- Author: Elex
-- Date: 2023-12-08 Friday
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
local FacilityCell_ui = class("FacilityCell_ui")

--#ui propertys


--#function
function FacilityCell_ui:create(owner, viewType, paramTable)
	local ret = FacilityCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FacilityCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FacilityCell_ui:initLang()
end

function FacilityCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FacilityCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FacilityCell_ui

