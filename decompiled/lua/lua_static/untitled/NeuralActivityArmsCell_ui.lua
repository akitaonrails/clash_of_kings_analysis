----------------------------
-- Author: Elex
-- Date: 2026-04-29 Wednesday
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
local NeuralActivityArmsCell_ui = class("NeuralActivityArmsCell_ui")

--#ui propertys


--#function
function NeuralActivityArmsCell_ui:create(owner, viewType, paramTable)
	local ret = NeuralActivityArmsCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NeuralActivityArmsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NeuralActivityArmsCell_ui:initLang()
end

function NeuralActivityArmsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NeuralActivityArmsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NeuralActivityArmsCell_ui:onlButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onlButtonGo", pSender, event)
end

return NeuralActivityArmsCell_ui

