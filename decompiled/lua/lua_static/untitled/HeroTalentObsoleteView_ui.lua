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
local HeroTalentObsoleteView_ui = class("HeroTalentObsoleteView_ui")

--#ui propertys


--#function
function HeroTalentObsoleteView_ui:create(owner, viewType, paramTable)
	local ret = HeroTalentObsoleteView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HeroTalentObsoleteView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroTalentObsoleteView_ui:initLang()
end

function HeroTalentObsoleteView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroTalentObsoleteView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroTalentObsoleteView_ui:onControlButton8(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton8", pSender, event)
end

function HeroTalentObsoleteView_ui:onButtonReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonReset", pSender, event)
end

return HeroTalentObsoleteView_ui

