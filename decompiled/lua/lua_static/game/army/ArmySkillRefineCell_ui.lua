----------------------------
-- Author: Elex
-- Date: 2021-10-20 Wednesday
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
local ArmySkillRefineCell_ui = class("ArmySkillRefineCell_ui")

--#ui propertys


--#function
function ArmySkillRefineCell_ui:create(owner, viewType, paramTable)
	local ret = ArmySkillRefineCell_ui.new()
	CustomUtility:LoadUi("SoldierSkillRefineCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmySkillRefineCell_ui:initLang()
end

function ArmySkillRefineCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmySkillRefineCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ArmySkillRefineCell_ui

