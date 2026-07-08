----------------------------
-- Author: Elex
-- Date: 2026-04-16 Thursday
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
local BuildUpgradeViewLua_ui = class("BuildUpgradeViewLua_ui")

--#ui propertys


--#function
function BuildUpgradeViewLua_ui:create(owner, viewType, paramTable)
	local ret = BuildUpgradeViewLua_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(22, true)
	CustomUtility:LoadUi("BuildUpgradeViewLua.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BuildUpgradeViewLua_ui:initLang()
end

function BuildUpgradeViewLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuildUpgradeViewLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BuildUpgradeViewLua_ui:onInstantClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInstantClick", pSender, event)
end

function BuildUpgradeViewLua_ui:onCreateOrUpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCreateOrUpClick", pSender, event)
end

function BuildUpgradeViewLua_ui:onGainExplainClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGainExplainClick", pSender, event)
end

return BuildUpgradeViewLua_ui

