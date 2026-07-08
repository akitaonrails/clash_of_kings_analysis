----------------------------
-- Author: Elex
-- Date: 2024-01-18 Thursday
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
local WeatureSkillInfoCell_ui = class("WeatureSkillInfoCell_ui")

--#ui propertys


--#function
function WeatureSkillInfoCell_ui:create(owner, viewType, paramTable)
	local ret = WeatureSkillInfoCell_ui.new()
	CustomUtility:LoadUi("WeatureSkillInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WeatureSkillInfoCell_ui:initLang()
end

function WeatureSkillInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WeatureSkillInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WeatureSkillInfoCell_ui

