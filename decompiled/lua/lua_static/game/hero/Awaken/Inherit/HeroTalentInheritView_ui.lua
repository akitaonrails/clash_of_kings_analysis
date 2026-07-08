----------------------------
-- Author: Elex
-- Date: 2021-11-08 Monday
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
local HeroTalentInheritView_ui = class("HeroTalentInheritView_ui")

--#ui propertys


--#function
function HeroTalentInheritView_ui:create(owner, viewType, paramTable)
	local ret = HeroTalentInheritView_ui.new()
	CustomUtility:LoadUi("HeroTalentInheritView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroTalentInheritView_ui:initLang()
	ButtonSmoker:setText(self.m_inheritBtn, "683485")
end

function HeroTalentInheritView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroTalentInheritView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroTalentInheritView_ui:onInheritOneClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInheritOneClick", pSender, event)
end

function HeroTalentInheritView_ui:onAddButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddButtonClick", pSender, event)
end

return HeroTalentInheritView_ui

