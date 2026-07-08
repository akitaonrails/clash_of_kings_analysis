----------------------------
-- Author: Elex
-- Date: 2019-10-23 Wednesday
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
local QueenWorldCupTaskListCell_ui = class("QueenWorldCupTaskListCell_ui")

--#ui propertys


--#function
function QueenWorldCupTaskListCell_ui:create(owner, viewType, paramTable)
	local ret = QueenWorldCupTaskListCell_ui.new()
	CustomUtility:LoadUi("QueenWorldCupTaskListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QueenWorldCupTaskListCell_ui:initLang()
end

function QueenWorldCupTaskListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QueenWorldCupTaskListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return QueenWorldCupTaskListCell_ui

