----------------------------
-- Author: Elex
-- Date: 2017-04-11 13:40:04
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
local DragonSkillIconCell_New_ui = class("DragonSkillIconCell_New_ui")

--#ui propertys


--#function
function DragonSkillIconCell_New_ui:create(owner, viewType)
	local ret = DragonSkillIconCell_New_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("DragonSkillIconCell_New.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillIconCell_New_ui:initLang()
end

function DragonSkillIconCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillIconCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonSkillIconCell_New_ui

