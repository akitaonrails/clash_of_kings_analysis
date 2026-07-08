----------------------------
-- Author: Elex
-- Date: 2026-04-21 Tuesday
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
local SoldierTrainingViewCell_ui = class("SoldierTrainingViewCell_ui")

--#ui propertys


--#function
function SoldierTrainingViewCell_ui:create(owner, viewType, paramTable)
	local ret = SoldierTrainingViewCell_ui.new()
	CustomUtility:LoadUi("SoldierTrainingViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SoldierTrainingViewCell_ui:initLang()
end

function SoldierTrainingViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoldierTrainingViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SoldierTrainingViewCell_ui

