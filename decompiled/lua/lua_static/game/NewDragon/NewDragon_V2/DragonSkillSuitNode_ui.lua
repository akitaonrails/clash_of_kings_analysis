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
local DragonSkillSuitNode_ui = class("DragonSkillSuitNode_ui")

--#ui propertys


--#function
function DragonSkillSuitNode_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillSuitNode_ui.new()
	CustomUtility:LoadUi("DragonSkillSuitNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillSuitNode_ui:initLang()
end

function DragonSkillSuitNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillSuitNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonSkillSuitNode_ui

