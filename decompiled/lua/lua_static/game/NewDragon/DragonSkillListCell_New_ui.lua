----------------------------
-- Author: Elex
-- Date: 2020-10-29 Thursday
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
local DragonSkillListCell_New_ui = class("DragonSkillListCell_New_ui")

--#ui propertys


--#function
function DragonSkillListCell_New_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillListCell_New_ui.new()
	CustomUtility:LoadUi("DragonSkillListCell_New.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillListCell_New_ui:initLang()
end

function DragonSkillListCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillListCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonSkillListCell_New_ui

