----------------------------
-- Author: Elex
-- Date: 2025-06-18 Wednesday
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
local DragonSkillUpgradeSelect_ui = class("DragonSkillUpgradeSelect_ui")

--#ui propertys


--#function
function DragonSkillUpgradeSelect_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillUpgradeSelect_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DragonSkillUpgradeSelect.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSkillUpgradeSelect_ui:initLang()
end

function DragonSkillUpgradeSelect_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillUpgradeSelect_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkillUpgradeSelect_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonSkillUpgradeSelect_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

return DragonSkillUpgradeSelect_ui

