----------------------------
-- Author: Elex
-- Date: 2026-03-03 Tuesday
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
local WorldBossResultMailCell_ui = class("WorldBossResultMailCell_ui")

--#ui propertys


--#function
function WorldBossResultMailCell_ui:create(owner, viewType, paramTable)
	local ret = WorldBossResultMailCell_ui.new()
	CustomUtility:LoadUi("WorldBossResultMailCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldBossResultMailCell_ui:initLang()
end

function WorldBossResultMailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldBossResultMailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldBossResultMailCell_ui:onRwd3BtnPressed(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRwd3BtnPressed", pSender, event)
end

return WorldBossResultMailCell_ui

