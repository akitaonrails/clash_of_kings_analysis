----------------------------
-- Author: Elex
-- Date: 2019-08-21 Wednesday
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
local ArmyReformSelectCell_ui = class("ArmyReformSelectCell_ui")

--#ui propertys


--#function
function ArmyReformSelectCell_ui:create(owner, viewType, paramTable)
	local ret = ArmyReformSelectCell_ui.new()
	CustomUtility:LoadUi("ArmyReformSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArmyReformSelectCell_ui:initLang()
end

function ArmyReformSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmyReformSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ArmyReformSelectCell_ui

