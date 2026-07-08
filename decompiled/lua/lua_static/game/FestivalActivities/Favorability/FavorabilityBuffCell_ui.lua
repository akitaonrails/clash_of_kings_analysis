----------------------------
-- Author: Elex
-- Date: 2019-06-04 Tuesday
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
local FavorabilityBuffCell_ui = class("FavorabilityBuffCell_ui")

--#ui propertys


--#function
function FavorabilityBuffCell_ui:create(owner, viewType, paramTable)
	local ret = FavorabilityBuffCell_ui.new()
	CustomUtility:LoadUi("FavorabilityBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FavorabilityBuffCell_ui:initLang()
end

function FavorabilityBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FavorabilityBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FavorabilityBuffCell_ui

