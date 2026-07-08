----------------------------
-- Author: Elex
-- Date: 2019-06-14 Friday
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
local DragonSoulTreasureSkillCell_ui = class("DragonSoulTreasureSkillCell_ui")

--#ui propertys


--#function
function DragonSoulTreasureSkillCell_ui:create(owner, viewType, paramTable)
	local ret = DragonSoulTreasureSkillCell_ui.new()
	CustomUtility:LoadUi("DragonSoulTreasureSkilCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSoulTreasureSkillCell_ui:initLang()
end

function DragonSoulTreasureSkillCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSoulTreasureSkillCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonSoulTreasureSkillCell_ui

