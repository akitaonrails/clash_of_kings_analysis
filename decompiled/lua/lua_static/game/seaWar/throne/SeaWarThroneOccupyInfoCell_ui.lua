----------------------------
-- Author: Elex
-- Date: 2022-03-10 Thursday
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
local SeaWarThroneOccupyInfoCell_ui = class("SeaWarThroneOccupyInfoCell_ui")

--#ui propertys


--#function
function SeaWarThroneOccupyInfoCell_ui:create(owner, viewType, paramTable)
	local ret = SeaWarThroneOccupyInfoCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("SeaWarThroneOccupyInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarThroneOccupyInfoCell_ui:initLang()
end

function SeaWarThroneOccupyInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarThroneOccupyInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SeaWarThroneOccupyInfoCell_ui

