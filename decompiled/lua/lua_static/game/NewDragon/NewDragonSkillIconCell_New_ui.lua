----------------------------
-- Author: Elex
-- Date: 2018-03-12 Monday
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
local NewDragonSkillIconCell_New_ui = class("NewDragonSkillIconCell_New_ui")

--#ui propertys


--#function
function NewDragonSkillIconCell_New_ui:create(owner, viewType)
	local ret = NewDragonSkillIconCell_New_ui.new()
	CustomUtility:LoadUi("NewDragonSkillIconCell_New.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewDragonSkillIconCell_New_ui:initLang()
end

function NewDragonSkillIconCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewDragonSkillIconCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewDragonSkillIconCell_New_ui

