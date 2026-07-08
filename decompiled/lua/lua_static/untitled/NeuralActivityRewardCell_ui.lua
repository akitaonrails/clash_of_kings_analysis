----------------------------
-- Author: Elex
-- Date: 2026-05-14 Thursday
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
local NeuralActivityRewardCell_ui = class("NeuralActivityRewardCell_ui")

--#ui propertys


--#function
function NeuralActivityRewardCell_ui:create(owner, viewType, paramTable)
	local ret = NeuralActivityRewardCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NeuralActivityRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NeuralActivityRewardCell_ui:initLang()
end

function NeuralActivityRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NeuralActivityRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NeuralActivityRewardCell_ui

