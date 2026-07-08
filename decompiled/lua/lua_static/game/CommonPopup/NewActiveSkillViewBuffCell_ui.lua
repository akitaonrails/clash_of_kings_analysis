----------------------------
-- Author: Elex
-- Date: 2024-07-03 Wednesday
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
local NewActiveSkillViewBuffCell_ui = class("NewActiveSkillViewBuffCell_ui")

--#ui propertys


--#function
function NewActiveSkillViewBuffCell_ui:create(owner, viewType, paramTable)
	local ret = NewActiveSkillViewBuffCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(504, true)
	CustomUtility:LoadUi("ActiveSkill_Buff_Cell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewActiveSkillViewBuffCell_ui:initLang()
end

function NewActiveSkillViewBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewActiveSkillViewBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewActiveSkillViewBuffCell_ui

