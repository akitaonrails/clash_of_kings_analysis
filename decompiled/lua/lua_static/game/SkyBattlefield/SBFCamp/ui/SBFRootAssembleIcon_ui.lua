----------------------------
-- Author: Elex
-- Date: 2026-01-30 Friday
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
local SBFRootAssembleIcon_ui = class("SBFRootAssembleIcon_ui")

--#ui propertys


--#function
function SBFRootAssembleIcon_ui:create(owner, viewType, paramTable)
	local ret = SBFRootAssembleIcon_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SBFRootAssembleIcon.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFRootAssembleIcon_ui:initLang()
end

function SBFRootAssembleIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFRootAssembleIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFRootAssembleIcon_ui:onControlButton1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton1", pSender, event)
end

function SBFRootAssembleIcon_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

return SBFRootAssembleIcon_ui

