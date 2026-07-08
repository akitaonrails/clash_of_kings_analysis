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
local NewWorldNeuralNeutralOpEffectView_ui = class("NewWorldNeuralNeutralOpEffectView_ui")

--#ui propertys


--#function
function NewWorldNeuralNeutralOpEffectView_ui:create(owner, viewType, paramTable)
	local ret = NewWorldNeuralNeutralOpEffectView_ui.new()
	CustomUtility:LoadUi("NewWorldNeuralNeutralOpEffectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewWorldNeuralNeutralOpEffectView_ui:initLang()
end

function NewWorldNeuralNeutralOpEffectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewWorldNeuralNeutralOpEffectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewWorldNeuralNeutralOpEffectView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return NewWorldNeuralNeutralOpEffectView_ui

