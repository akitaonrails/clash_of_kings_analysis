----------------------------
-- Author: Elex
-- Date: 2025-06-11 Wednesday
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
local DragonSkillChangeCell_New_ui = class("DragonSkillChangeCell_New_ui")

--#ui propertys


--#function
function DragonSkillChangeCell_New_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillChangeCell_New_ui.new()
	CustomUtility:LoadUi("DragonSkillChangeCell_New.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillChangeCell_New_ui:initLang()
	LabelSmoker:setText(self.m_replaceLabel, "164823")
end

function DragonSkillChangeCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillChangeCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonSkillChangeCell_New_ui

