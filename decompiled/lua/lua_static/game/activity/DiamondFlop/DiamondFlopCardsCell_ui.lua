----------------------------
-- Author: Elex
-- Date: 2021-03-15 Monday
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
local DiamondFlopCardsCell_ui = class("DiamondFlopCardsCell_ui")

--#ui propertys


--#function
function DiamondFlopCardsCell_ui:create(owner, viewType, paramTable)
	local ret = DiamondFlopCardsCell_ui.new()
	CustomUtility:LoadUi("DiamondFlopCardsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DiamondFlopCardsCell_ui:initLang()
end

function DiamondFlopCardsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DiamondFlopCardsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DiamondFlopCardsCell_ui

