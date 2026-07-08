----------------------------
-- Author: Elex
-- Date: 2017-07-11 11:09:30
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
local EggRhexisEggCell_ui = class("EggRhexisEggCell_ui")

--#ui propertys


--#function
function EggRhexisEggCell_ui:create(owner, viewType)
	local ret = EggRhexisEggCell_ui.new()
	CustomUtility:LoadUi("EggRhexisEggCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EggRhexisEggCell_ui:initLang()
end

function EggRhexisEggCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EggRhexisEggCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EggRhexisEggCell_ui

