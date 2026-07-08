----------------------------
-- Author: Elex
-- Date: 2019-06-11 Tuesday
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
local DragonSkillIconCell_ui = class("DragonSkillIconCell_ui")

--#ui propertys


--#function
function DragonSkillIconCell_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillIconCell_ui.new()
	CustomUtility:LoadUi("DragonSkillIconCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillIconCell_ui:initLang()
end

function DragonSkillIconCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillIconCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkillIconCell_ui:onClickItemBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickItemBtn", pSender, event)
end

return DragonSkillIconCell_ui

