----------------------------
-- Author: Elex
-- Date: 2024-07-10 Wednesday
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
local SBFNPCIcon_ui = class("SBFNPCIcon_ui")

--#ui propertys


--#function
function SBFNPCIcon_ui:create(owner, viewType, paramTable)
	local ret = SBFNPCIcon_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SBFNPCIcon.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFNPCIcon_ui:initLang()
end

function SBFNPCIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFNPCIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFNPCIcon_ui:onControlButton1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton1", pSender, event)
end

function SBFNPCIcon_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

function SBFNPCIcon_ui:onControlButton3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton3", pSender, event)
end

function SBFNPCIcon_ui:onControlButton4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton4", pSender, event)
end

return SBFNPCIcon_ui

