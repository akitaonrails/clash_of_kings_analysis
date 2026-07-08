----------------------------
-- Author: Elex
-- Date: 2020-11-18 Wednesday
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
local HeroChangeEquipSuitFilterCell_ui = class("HeroChangeEquipSuitFilterCell_ui")

--#ui propertys


--#function
function HeroChangeEquipSuitFilterCell_ui:create(owner, viewType, paramTable)
	local ret = HeroChangeEquipSuitFilterCell_ui.new()
	CustomUtility:LoadUi("HeroChangeEquipSuitFilterCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroChangeEquipSuitFilterCell_ui:initLang()
end

function HeroChangeEquipSuitFilterCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroChangeEquipSuitFilterCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroChangeEquipSuitFilterCell_ui

