----------------------------
-- Author: Elex
-- Date: 2025-07-21 Monday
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
local PropRecyclingFurnace_ui = class("PropRecyclingFurnace_ui")

--#ui propertys


--#function
function PropRecyclingFurnace_ui:create(owner, viewType, paramTable)
	local ret = PropRecyclingFurnace_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PropRecyclingFurnace.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PropRecyclingFurnace_ui:initLang()
end

function PropRecyclingFurnace_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PropRecyclingFurnace_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PropRecyclingFurnace_ui:onButtonSelete(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonSelete", pSender, event)
end

function PropRecyclingFurnace_ui:onButtonSelete(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonSelete", pSender, event)
end

function PropRecyclingFurnace_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return PropRecyclingFurnace_ui

