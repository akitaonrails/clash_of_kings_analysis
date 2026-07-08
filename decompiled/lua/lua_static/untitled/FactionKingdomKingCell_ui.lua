----------------------------
-- Author: Elex
-- Date: 2023-08-23 Wednesday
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
local FactionKingdomKingCell_ui = class("FactionKingdomKingCell_ui")

--#ui propertys


--#function
function FactionKingdomKingCell_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomKingCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionKingdomKingCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomKingCell_ui:initLang()
end

function FactionKingdomKingCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomKingCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomKingCell_ui:onClickKingCell(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickKingCell", pSender, event)
end

return FactionKingdomKingCell_ui

