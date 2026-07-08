----------------------------
-- Author: Elex
-- Date: 2021-12-22 Wednesday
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
local HeroTalentPopUpView_ui = class("HeroTalentPopUpView_ui")

--#ui propertys


--#function
function HeroTalentPopUpView_ui:create(owner, viewType, paramTable)
	local ret = HeroTalentPopUpView_ui.new()
	CustomUtility:LoadUi("HeroTalentPopViewLua_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroTalentPopUpView_ui:initLang()
end

function HeroTalentPopUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroTalentPopUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroTalentPopUpView_ui:onUpdateOneClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpdateOneClick", pSender, event)
end

function HeroTalentPopUpView_ui:onUpdateMaxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpdateMaxClick", pSender, event)
end

function HeroTalentPopUpView_ui:onInheritOneClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInheritOneClick", pSender, event)
end

return HeroTalentPopUpView_ui

