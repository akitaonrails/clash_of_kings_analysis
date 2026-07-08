----------------------------
-- Author: Elex
-- Date: 2025-08-14 Thursday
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
local SBFSwitchItem_ui = class("SBFSwitchItem_ui")

--#ui propertys


--#function
function SBFSwitchItem_ui:create(owner, viewType, paramTable)
	local ret = SBFSwitchItem_ui.new()
	CustomUtility:LoadUi("SBFSwitchItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFSwitchItem_ui:initLang()
end

function SBFSwitchItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFSwitchItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFSwitchItem_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

return SBFSwitchItem_ui

