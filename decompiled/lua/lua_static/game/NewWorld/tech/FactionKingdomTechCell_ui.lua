----------------------------
-- Author: Elex
-- Date: 2025-03-04 Tuesday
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
local FactionKingdomTechCell_ui = class("FactionKingdomTechCell_ui")

--#ui propertys


--#function
function FactionKingdomTechCell_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomTechCell_ui.new()
	CustomUtility:LoadUi("FactionKingdomTechCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomTechCell_ui:initLang()
end

function FactionKingdomTechCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomTechCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomTechCell_ui:onControlButton1670228080(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton1670228080", pSender, event)
end

return FactionKingdomTechCell_ui

