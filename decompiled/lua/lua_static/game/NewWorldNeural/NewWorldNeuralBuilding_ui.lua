----------------------------
-- Author: Elex
-- Date: 2026-05-12 Tuesday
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
local NewWorldNeuralBuilding_ui = class("NewWorldNeuralBuilding_ui")

--#ui propertys


--#function
function NewWorldNeuralBuilding_ui:create(owner, viewType, paramTable)
	local ret = NewWorldNeuralBuilding_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NewWorldNeuralBuilding.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewWorldNeuralBuilding_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52793087")
end

function NewWorldNeuralBuilding_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewWorldNeuralBuilding_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewWorldNeuralBuilding_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

function NewWorldNeuralBuilding_ui:onBackCommon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackCommon", pSender, event)
end

function NewWorldNeuralBuilding_ui:onButtonEffect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonEffect", pSender, event)
end

return NewWorldNeuralBuilding_ui

