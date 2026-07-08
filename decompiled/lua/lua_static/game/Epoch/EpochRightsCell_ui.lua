----------------------------
-- Author: Elex
-- Date: 2021-06-17 Thursday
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
local EpochRightsCell_ui = class("EpochRightsCell_ui")

--#ui propertys


--#function
function EpochRightsCell_ui:create(owner, viewType, paramTable)
	local ret = EpochRightsCell_ui.new()
	CustomUtility:LoadUi("EpochRightsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EpochRightsCell_ui:initLang()
end

function EpochRightsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EpochRightsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EpochRightsCell_ui

