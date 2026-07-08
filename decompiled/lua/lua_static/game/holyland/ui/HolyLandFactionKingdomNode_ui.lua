----------------------------
-- Author: Elex
-- Date: 2025-08-12 Tuesday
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
local HolyLandFactionKingdomNode_ui = class("HolyLandFactionKingdomNode_ui")

--#ui propertys


--#function
function HolyLandFactionKingdomNode_ui:create(owner, viewType, paramTable)
	local ret = HolyLandFactionKingdomNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandFactionKingdomNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandFactionKingdomNode_ui:initLang()
end

function HolyLandFactionKingdomNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandFactionKingdomNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandFactionKingdomNode_ui

