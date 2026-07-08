----------------------------
-- Author: Elex
-- Date: 2025-09-28 Sunday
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
local HeroSkillLayer_New_ui = class("HeroSkillLayer_New_ui")

--#ui propertys


--#function
function HeroSkillLayer_New_ui:create(owner, viewType, paramTable)
	local ret = HeroSkillLayer_New_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HeroSkillLayer_New_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroSkillLayer_New_ui:initLang()
end

function HeroSkillLayer_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroSkillLayer_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroSkillLayer_New_ui:onInitiativeButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInitiativeButtonClick", pSender, event)
end

function HeroSkillLayer_New_ui:onProprietaryButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onProprietaryButtonClick", pSender, event)
end

return HeroSkillLayer_New_ui

