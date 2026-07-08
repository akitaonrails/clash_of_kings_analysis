----------------------------
-- Author: Elex
-- Date: 2021-03-23 Tuesday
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
local DiamondFlopCard_ui = class("DiamondFlopCard_ui")

--#ui propertys


--#function
function DiamondFlopCard_ui:create(owner, viewType, paramTable)
	local ret = DiamondFlopCard_ui.new()
	CustomUtility:LoadUi("DiamondFlopCard.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DiamondFlopCard_ui:initLang()
	LabelSmoker:setText(self.m_nodeFree, "9711906")
end

function DiamondFlopCard_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DiamondFlopCard_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DiamondFlopCard_ui

