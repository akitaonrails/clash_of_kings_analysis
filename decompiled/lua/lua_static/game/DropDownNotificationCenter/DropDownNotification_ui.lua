----------------------------
-- Author: Elex
-- Date: 2025-09-30 Tuesday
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
local DropDownNotification_ui = class("DropDownNotification_ui")

--#ui propertys


--#function
function DropDownNotification_ui:create(owner, viewType, paramTable)
	local ret = DropDownNotification_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DropDownNotification.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DropDownNotification_ui:initLang()
end

function DropDownNotification_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DropDownNotification_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DropDownNotification_ui:onControlButton50(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton50", pSender, event)
end

function DropDownNotification_ui:onGotoClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoClicked", pSender, event)
end

function DropDownNotification_ui:onCloseClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClicked", pSender, event)
end

return DropDownNotification_ui

