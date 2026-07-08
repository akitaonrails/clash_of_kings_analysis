----------------------------
-- Author: Elex
-- Date: 2026-05-11 Monday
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
local NeuralBuildingPanle_ui = class("NeuralBuildingPanle_ui")

--#ui propertys


--#function
function NeuralBuildingPanle_ui:create(owner, viewType, paramTable)
	local ret = NeuralBuildingPanle_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NeuralBuildingPanle.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NeuralBuildingPanle_ui:initLang()
	ButtonSmoker:setText(self.m_pControlButton8, "681504")
end

function NeuralBuildingPanle_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NeuralBuildingPanle_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NeuralBuildingPanle_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return NeuralBuildingPanle_ui

