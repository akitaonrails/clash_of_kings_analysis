----------------------------
-- Author: Elex
-- Date: 2026-04-28 Tuesday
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
local NeuralDragonCell_ui = class("NeuralDragonCell_ui")

--#ui propertys


--#function
function NeuralDragonCell_ui:create(owner, viewType, paramTable)
	local ret = NeuralDragonCell_ui.new()
	CustomUtility:DoRes(204, true)
	CustomUtility:LoadUi("NeuralDragonCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NeuralDragonCell_ui:initLang()
end

function NeuralDragonCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NeuralDragonCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NeuralDragonCell_ui

