----------------------------
-- Author: Elex
-- Date: 2022-03-29 Tuesday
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
local DragonSkillUpgradeCell_New_ui = class("DragonSkillUpgradeCell_New_ui")

--#ui propertys


--#function
function DragonSkillUpgradeCell_New_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillUpgradeCell_New_ui.new()
	CustomUtility:LoadUi("DragonSkillUpgradeCell_New.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillUpgradeCell_New_ui:initLang()
end

function DragonSkillUpgradeCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillUpgradeCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkillUpgradeCell_New_ui:onClickLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLock", pSender, event)
end

return DragonSkillUpgradeCell_New_ui

