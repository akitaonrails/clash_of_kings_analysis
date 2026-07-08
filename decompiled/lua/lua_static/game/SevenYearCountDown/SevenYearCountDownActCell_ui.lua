----------------------------
-- Author: Elex
-- Date: 2021-06-29 Tuesday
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
local SevenYearCountDownActCell_ui = class("SevenYearCountDownActCell_ui")

--#ui propertys


--#function
function SevenYearCountDownActCell_ui:create(owner, viewType, paramTable)
	local ret = SevenYearCountDownActCell_ui.new()
	CustomUtility:LoadUi("SevenYearCountDownActCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SevenYearCountDownActCell_ui:initLang()
end

function SevenYearCountDownActCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenYearCountDownActCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SevenYearCountDownActCell_ui

