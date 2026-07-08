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
local NewWorldNeuralDetails_ui = class("NewWorldNeuralDetails_ui")

--#ui propertys


--#function
function NewWorldNeuralDetails_ui:create(owner, viewType, paramTable)
	local ret = NewWorldNeuralDetails_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(504, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewWorldNeuralDetails.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewWorldNeuralDetails_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52793087")
end

function NewWorldNeuralDetails_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewWorldNeuralDetails_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewWorldNeuralDetails_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

function NewWorldNeuralDetails_ui:onBackCommon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackCommon", pSender, event)
end

return NewWorldNeuralDetails_ui

