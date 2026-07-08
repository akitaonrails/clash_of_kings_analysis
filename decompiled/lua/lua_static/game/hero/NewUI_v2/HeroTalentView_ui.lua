----------------------------
-- Author: Elex
-- Date: 2025-07-08 Tuesday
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
local HeroTalentView_ui = class("HeroTalentView_ui")

--#ui propertys


--#function
function HeroTalentView_ui:create(owner, viewType, paramTable)
	local ret = HeroTalentView_ui.new()
	CustomUtility:LoadUi("HeroTalentViewLua_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroTalentView_ui:initLang()
end

function HeroTalentView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroTalentView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroTalentView_ui:onTabClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick1", pSender, event)
end

function HeroTalentView_ui:onTabClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick2", pSender, event)
end

function HeroTalentView_ui:onTabClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick3", pSender, event)
end

function HeroTalentView_ui:onSkillReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSkillReset", pSender, event)
end

return HeroTalentView_ui

