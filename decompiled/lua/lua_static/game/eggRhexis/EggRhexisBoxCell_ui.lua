----------------------------
-- Author: Elex
-- Date: 2017-07-24 14:07:11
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
local EggRhexisBoxCell_ui = class("EggRhexisBoxCell_ui")

--#ui propertys


--#function
function EggRhexisBoxCell_ui:create(owner, viewType)
	local ret = EggRhexisBoxCell_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("EggRhexisBoxCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EggRhexisBoxCell_ui:initLang()
end

function EggRhexisBoxCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EggRhexisBoxCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EggRhexisBoxCell_ui

