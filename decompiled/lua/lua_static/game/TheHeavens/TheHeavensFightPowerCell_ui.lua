----------------------------
-- Author: Elex
-- Date: 2020-08-11 Tuesday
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
local TheHeavensFightPowerCell_ui = class("TheHeavensFightPowerCell_ui")

--#ui propertys


--#function
function TheHeavensFightPowerCell_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensFightPowerCell_ui.new()
	CustomUtility:LoadUi("TheHeavensFightPowerCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensFightPowerCell_ui:initLang()
end

function TheHeavensFightPowerCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensFightPowerCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TheHeavensFightPowerCell_ui

