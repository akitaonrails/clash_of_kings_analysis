----------------------------
-- Author: Elex
-- Date: 2019-03-19 Tuesday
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
local KingReturnMissionDayCell_ui = class("KingReturnMissionDayCell_ui")

--#ui propertys


--#function
function KingReturnMissionDayCell_ui:create(owner, viewType, paramTable)
	local ret = KingReturnMissionDayCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("KingReturnMissionDayCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingReturnMissionDayCell_ui:initLang()
end

function KingReturnMissionDayCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnMissionDayCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingReturnMissionDayCell_ui

