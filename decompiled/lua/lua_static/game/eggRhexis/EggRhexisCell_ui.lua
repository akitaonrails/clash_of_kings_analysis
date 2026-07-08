----------------------------
-- Author: Elex
-- Date: 2017-06-05 18:04:06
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
local EggRhexisCell_ui = class("EggRhexisCell_ui")

--#ui propertys


--#function
function EggRhexisCell_ui:create(owner, viewType)
	local ret = EggRhexisCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("EggRhexisCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EggRhexisCell_ui:initLang()
end

function EggRhexisCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EggRhexisCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EggRhexisCell_ui

