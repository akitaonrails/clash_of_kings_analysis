----------------------------
-- Author: Elex
-- Date: 2022-09-21 Wednesday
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
local JourneyOfKingCell_ui = class("JourneyOfKingCell_ui")

--#ui propertys


--#function
function JourneyOfKingCell_ui:create(owner, viewType, paramTable)
	local ret = JourneyOfKingCell_ui.new()
	CustomUtility:LoadUi("JourneyOfKingCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function JourneyOfKingCell_ui:initLang()
end

function JourneyOfKingCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function JourneyOfKingCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return JourneyOfKingCell_ui

