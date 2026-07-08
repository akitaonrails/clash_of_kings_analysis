----------------------------
-- Author: Elex
-- Date: 2026-05-09 Saturday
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
local SoldierTrainingSkillAttrViewCell_ui = class("SoldierTrainingSkillAttrViewCell_ui")

--#ui propertys


--#function
function SoldierTrainingSkillAttrViewCell_ui:create(owner, viewType, paramTable)
	local ret = SoldierTrainingSkillAttrViewCell_ui.new()
	CustomUtility:LoadUi("SoldierTrainingSkillAttrViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SoldierTrainingSkillAttrViewCell_ui:initLang()
end

function SoldierTrainingSkillAttrViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoldierTrainingSkillAttrViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SoldierTrainingSkillAttrViewCell_ui

