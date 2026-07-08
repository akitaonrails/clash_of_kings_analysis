----------------------------
-- Author: Elex
-- Date: 2024-03-05 Tuesday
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
local PVEDungeonBoxCell_ui = class("PVEDungeonBoxCell_ui")

--#ui propertys


--#function
function PVEDungeonBoxCell_ui:create(owner, viewType, paramTable)
	local ret = PVEDungeonBoxCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEDungeonBoxCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEDungeonBoxCell_ui:initLang()
end

function PVEDungeonBoxCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEDungeonBoxCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PVEDungeonBoxCell_ui

