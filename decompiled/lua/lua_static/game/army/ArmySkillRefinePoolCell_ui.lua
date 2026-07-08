----------------------------
-- Author: Elex
-- Date: 2021-10-19 Tuesday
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
local ArmySkillRefinePoolCell_ui = class("ArmySkillRefinePoolCell_ui")

--#ui propertys


--#function
function ArmySkillRefinePoolCell_ui:create(owner, viewType, paramTable)
	local ret = ArmySkillRefinePoolCell_ui.new()
	CustomUtility:LoadUi("SoldierSkillRefinePoolCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmySkillRefinePoolCell_ui:initLang()
end

function ArmySkillRefinePoolCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmySkillRefinePoolCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ArmySkillRefinePoolCell_ui

