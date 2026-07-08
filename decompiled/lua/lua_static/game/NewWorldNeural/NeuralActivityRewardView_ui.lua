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
local NeuralActivityRewardView_ui = class("NeuralActivityRewardView_ui")

--#ui propertys


--#function
function NeuralActivityRewardView_ui:create(owner, viewType, paramTable)
	local ret = NeuralActivityRewardView_ui.new()
	CustomUtility:LoadUi("NeuralActivityRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NeuralActivityRewardView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function NeuralActivityRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NeuralActivityRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NeuralActivityRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return NeuralActivityRewardView_ui

