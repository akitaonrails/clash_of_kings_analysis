----------------------------
-- Author: Elex
-- Date: 2024-06-06 Thursday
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
local FactionWarzoneCell_ui = class("FactionWarzoneCell_ui")

--#ui propertys


--#function
function FactionWarzoneCell_ui:create(owner, viewType, paramTable)
	local ret = FactionWarzoneCell_ui.new()
	CustomUtility:LoadUi("SBFRankWarzoneCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionWarzoneCell_ui:initLang()
end

function FactionWarzoneCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionWarzoneCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FactionWarzoneCell_ui

