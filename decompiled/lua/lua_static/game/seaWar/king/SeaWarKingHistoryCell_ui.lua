----------------------------
-- Author: Elex
-- Date: 2022-07-13 Wednesday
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
local SeaWarKingHistoryCell_ui = class("SeaWarKingHistoryCell_ui")

--#ui propertys


--#function
function SeaWarKingHistoryCell_ui:create(owner, viewType, paramTable)
	local ret = SeaWarKingHistoryCell_ui.new()
	CustomUtility:LoadUi("SeaWarKingHistoryCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarKingHistoryCell_ui:initLang()
end

function SeaWarKingHistoryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarKingHistoryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SeaWarKingHistoryCell_ui

