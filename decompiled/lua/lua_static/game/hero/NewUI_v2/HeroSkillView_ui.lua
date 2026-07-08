----------------------------
-- Author: Elex
-- Date: 2018-04-12 Thursday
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
local HeroSkillView_ui = class("HeroSkillView_ui")

--#ui propertys


--#function
function HeroSkillView_ui:create(owner, viewType)
	local ret = HeroSkillView_ui.new()
	CustomUtility:LoadUi("HeroSkillLayer_New_v2.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroSkillView_ui:initLang()
end

function HeroSkillView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroSkillView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroSkillView_ui:onInitiativeButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInitiativeButtonClick", pSender, event)
end

function HeroSkillView_ui:onProprietaryButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onProprietaryButtonClick", pSender, event)
end

return HeroSkillView_ui

