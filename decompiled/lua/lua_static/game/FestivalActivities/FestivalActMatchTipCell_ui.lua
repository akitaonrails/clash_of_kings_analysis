----------------------------
-- Author: Elex
-- Date: 2020-10-13 Tuesday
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
local FestivalActMatchTipCell_ui = class("FestivalActMatchTipCell_ui")

--#ui propertys


--#function
function FestivalActMatchTipCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActMatchTipCell_ui.new()
	CustomUtility:LoadUi("FestivalActMatchTipCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActMatchTipCell_ui:initLang()
end

function FestivalActMatchTipCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActMatchTipCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActMatchTipCell_ui

