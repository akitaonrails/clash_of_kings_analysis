----------------------------
-- Author: Elex
-- Date: 2021-02-04 Thursday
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
local HeroLuckDrawYesNoDialog_ui = class("HeroLuckDrawYesNoDialog_ui")

--#ui propertys


--#function
function HeroLuckDrawYesNoDialog_ui:create(owner, viewType, paramTable)
	local ret = HeroLuckDrawYesNoDialog_ui.new()
	CustomUtility:LoadUi("HeroLuckDrawYesNoDialog.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroLuckDrawYesNoDialog_ui:initLang()
end

function HeroLuckDrawYesNoDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroLuckDrawYesNoDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroLuckDrawYesNoDialog_ui:keyPressedBtnOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "keyPressedBtnOk", pSender, event)
end

function HeroLuckDrawYesNoDialog_ui:keyPressedBtnNo(pSender, event)
	ButtonSmoker:forwardFunction(self, "keyPressedBtnNo", pSender, event)
end

return HeroLuckDrawYesNoDialog_ui

