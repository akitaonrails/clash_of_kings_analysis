----------------------------
-- Author: Elex
-- Date: 2026-05-19 Tuesday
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
local NewWorldNeuralActivity_ui = class("NewWorldNeuralActivity_ui")

--#ui propertys


--#function
function NewWorldNeuralActivity_ui:create(owner, viewType, paramTable)
	local ret = NewWorldNeuralActivity_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewWorldNeuralActivity.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewWorldNeuralActivity_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF11, "102139")
	ButtonSmoker:setText(self.m_pControlButton5, "681504")
end

function NewWorldNeuralActivity_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewWorldNeuralActivity_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewWorldNeuralActivity_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

function NewWorldNeuralActivity_ui:onClickFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFaq", pSender, event)
end

function NewWorldNeuralActivity_ui:onButtonReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonReward", pSender, event)
end

return NewWorldNeuralActivity_ui

