----------------------------
-- Author: Elex
-- Date: 2025-06-13 Friday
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
local NewDragonSkillChangeCell_New_ui = class("NewDragonSkillChangeCell_New_ui")

--#ui propertys


--#function
function NewDragonSkillChangeCell_New_ui:create(owner, viewType, paramTable)
	local ret = NewDragonSkillChangeCell_New_ui.new()
	CustomUtility:LoadUi("NewDragonSkillChangeCell_New.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewDragonSkillChangeCell_New_ui:initLang()
end

function NewDragonSkillChangeCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewDragonSkillChangeCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewDragonSkillChangeCell_New_ui

