----------------------------
-- Author: Elex
-- Date: 2020-03-03 Tuesday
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
local FestivalActWorldCupSessionCell_ui = class("FestivalActWorldCupSessionCell_ui")

--#ui propertys


--#function
function FestivalActWorldCupSessionCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWorldCupSessionCell_ui.new()
	CustomUtility:LoadUi("FestivalActWorldCupSessionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActWorldCupSessionCell_ui:initLang()
end

function FestivalActWorldCupSessionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWorldCupSessionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActWorldCupSessionCell_ui

