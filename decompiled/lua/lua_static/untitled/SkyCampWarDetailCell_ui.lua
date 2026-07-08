----------------------------
-- Author: Elex
-- Date: 2024-03-06 Wednesday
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
local SkyCampWarDetailCell_ui = class("SkyCampWarDetailCell_ui")

--#ui propertys


--#function
function SkyCampWarDetailCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCampWarDetailCell_ui.new()
	CustomUtility:LoadUi("SkyCampWarDetailCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCampWarDetailCell_ui:initLang()
end

function SkyCampWarDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCampWarDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCampWarDetailCell_ui:onGoHomeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoHomeClick", pSender, event)
end

function SkyCampWarDetailCell_ui:onDaJieClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDaJieClick", pSender, event)
end

function SkyCampWarDetailCell_ui:onSpeedClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSpeedClick", pSender, event)
end

return SkyCampWarDetailCell_ui

