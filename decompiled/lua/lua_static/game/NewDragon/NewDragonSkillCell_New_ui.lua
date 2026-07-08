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
local NewDragonSkillCell_New_ui = class("NewDragonSkillCell_New_ui")

--#ui propertys


--#function
function NewDragonSkillCell_New_ui:create(owner, viewType)
	local ret = NewDragonSkillCell_New_ui.new()
	CustomUtility:LoadUi("NewDragonSkillCell_New.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewDragonSkillCell_New_ui:initLang()
end

function NewDragonSkillCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewDragonSkillCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewDragonSkillCell_New_ui

