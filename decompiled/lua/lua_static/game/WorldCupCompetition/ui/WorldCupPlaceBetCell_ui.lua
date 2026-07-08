----------------------------
-- Author: Elex
-- Date: 2026-05-21 Thursday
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
local WorldCupPlaceBetCell_ui = class("WorldCupPlaceBetCell_ui")

--#ui propertys


--#function
function WorldCupPlaceBetCell_ui:create(owner, viewType, paramTable)
	local ret = WorldCupPlaceBetCell_ui.new()
	CustomUtility:LoadUi("WorldCupPlaceBetCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCupPlaceBetCell_ui:initLang()
end

function WorldCupPlaceBetCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCupPlaceBetCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WorldCupPlaceBetCell_ui

