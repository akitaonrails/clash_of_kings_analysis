----------------------------
-- Author: Elex
-- Date: 2024-05-08 Wednesday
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
local TheHeavensIslandCell_ui = class("TheHeavensIslandCell_ui")

--#ui propertys


--#function
function TheHeavensIslandCell_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensIslandCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TheHeavensIslandCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensIslandCell_ui:initLang()
	LabelSmoker:setText(self.m_lblRequire, "52027180")
	LabelSmoker:setText(self.m_lblReward1, "52027186")
end

function TheHeavensIslandCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensIslandCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TheHeavensIslandCell_ui

