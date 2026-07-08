----------------------------
-- Author: Elex
-- Date: 2020-03-17 Tuesday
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
local FestivalActSearchPlayerCell_ui = class("FestivalActSearchPlayerCell_ui")

--#ui propertys


--#function
function FestivalActSearchPlayerCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActSearchPlayerCell_ui.new()
	CustomUtility:DoRes(307, true)
	CustomUtility:LoadUi("FestivalActSearchPlayerCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActSearchPlayerCell_ui:initLang()
end

function FestivalActSearchPlayerCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActSearchPlayerCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActSearchPlayerCell_ui

