----------------------------
-- Author: Elex
-- Date: 2025-03-03 Monday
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
local FactionKingdomTechDonateView_ui = class("FactionKingdomTechDonateView_ui")

--#ui propertys


--#function
function FactionKingdomTechDonateView_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomTechDonateView_ui.new()
	CustomUtility:LoadUi("FactionKingdomTechDonateView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomTechDonateView_ui:initLang()
end

function FactionKingdomTechDonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomTechDonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomTechDonateView_ui:onDonateClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonateClick", pSender, event)
end

function FactionKingdomTechDonateView_ui:onReduceClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReduceClick", pSender, event)
end

function FactionKingdomTechDonateView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FactionKingdomTechDonateView_ui:closeView(pSender, event)
	ButtonSmoker:forwardFunction(self, "closeView", pSender, event)
end

return FactionKingdomTechDonateView_ui

