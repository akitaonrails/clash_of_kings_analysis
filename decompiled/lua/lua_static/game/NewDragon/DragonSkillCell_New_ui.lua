----------------------------
-- Author: Elex
-- Date: 2017-08-08 16:39:18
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
local DragonSkillCell_New_ui = class("DragonSkillCell_New_ui")

--#ui propertys


--#function
function DragonSkillCell_New_ui:create(owner, viewType)
	local ret = DragonSkillCell_New_ui.new()
	CustomUtility:LoadUi("DragonSkillCell_New.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillCell_New_ui:initLang()
end

function DragonSkillCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonSkillCell_New_ui

