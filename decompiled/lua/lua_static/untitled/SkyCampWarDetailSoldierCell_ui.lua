----------------------------
-- Author: Elex
-- Date: 2024-03-06 Wednesday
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
local SkyCampWarDetailSoldierCell_ui = class("SkyCampWarDetailSoldierCell_ui")

--#ui propertys


--#function
function SkyCampWarDetailSoldierCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCampWarDetailSoldierCell_ui.new()
	CustomUtility:DoRes(204, true)
	CustomUtility:LoadUi("SkyCampWarDetailSoldierCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCampWarDetailSoldierCell_ui:initLang()
end

function SkyCampWarDetailSoldierCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCampWarDetailSoldierCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyCampWarDetailSoldierCell_ui

