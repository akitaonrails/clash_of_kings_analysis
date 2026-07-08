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
local FactionKingdomKingShowNewCell_ui = class("FactionKingdomKingShowNewCell_ui")

--#ui propertys


--#function
function FactionKingdomKingShowNewCell_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomKingShowNewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionKingdomKingShowNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomKingShowNewCell_ui:initLang()
end

function FactionKingdomKingShowNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomKingShowNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FactionKingdomKingShowNewCell_ui

