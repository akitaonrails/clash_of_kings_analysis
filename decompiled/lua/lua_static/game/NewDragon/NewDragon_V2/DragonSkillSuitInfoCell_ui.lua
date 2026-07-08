----------------------------
-- Author: Elex
-- Date: 2025-06-05 Thursday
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
local DragonSkillSuitInfoCell_ui = class("DragonSkillSuitInfoCell_ui")

--#ui propertys


--#function
function DragonSkillSuitInfoCell_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillSuitInfoCell_ui.new()
	CustomUtility:LoadUi("DragonSkillSuitInfoCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillSuitInfoCell_ui:initLang()
end

function DragonSkillSuitInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillSuitInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonSkillSuitInfoCell_ui

