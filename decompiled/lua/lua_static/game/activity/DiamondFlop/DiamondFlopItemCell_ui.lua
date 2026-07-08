----------------------------
-- Author: Elex
-- Date: 2021-03-17 Wednesday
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
local DiamondFlopItemCell_ui = class("DiamondFlopItemCell_ui")

--#ui propertys


--#function
function DiamondFlopItemCell_ui:create(owner, viewType, paramTable)
	local ret = DiamondFlopItemCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DiamondFlopItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DiamondFlopItemCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF52, "111122")
end

function DiamondFlopItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DiamondFlopItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DiamondFlopItemCell_ui

