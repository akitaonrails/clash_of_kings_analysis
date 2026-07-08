----------------------------
-- Author: Elex
-- Date: 2020-04-21 Tuesday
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
local StrongestLordEventCell_ui = class("StrongestLordEventCell_ui")

--#ui propertys


--#function
function StrongestLordEventCell_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordEventCell_ui.new()
	CustomUtility:LoadUi("StrongestLordEventCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StrongestLordEventCell_ui:initLang()
end

function StrongestLordEventCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordEventCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return StrongestLordEventCell_ui

