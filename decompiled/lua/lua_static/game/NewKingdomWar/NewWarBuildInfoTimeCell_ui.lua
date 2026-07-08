----------------------------
-- Author: Elex
-- Date: 2018-03-16 Friday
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
local NewWarBuildInfoTimeCell_ui = class("NewWarBuildInfoTimeCell_ui")

--#ui propertys


--#function
function NewWarBuildInfoTimeCell_ui:create(owner, viewType)
	local ret = NewWarBuildInfoTimeCell_ui.new()
	CustomUtility:LoadUi("NewWarBuildInfoTimeCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewWarBuildInfoTimeCell_ui:initLang()
end

function NewWarBuildInfoTimeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewWarBuildInfoTimeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewWarBuildInfoTimeCell_ui

