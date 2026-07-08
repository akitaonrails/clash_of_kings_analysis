----------------------------
-- Author: Elex
-- Date: 2025-12-09 Tuesday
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
local SBFSwitchMessageView_ui = class("SBFSwitchMessageView_ui")

--#ui propertys


--#function
function SBFSwitchMessageView_ui:create(owner, viewType, paramTable)
	local ret = SBFSwitchMessageView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFSwitchMessageView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFSwitchMessageView_ui:initLang()
end

function SBFSwitchMessageView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFSwitchMessageView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFSwitchMessageView_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

return SBFSwitchMessageView_ui

