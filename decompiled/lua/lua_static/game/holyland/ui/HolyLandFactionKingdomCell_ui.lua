----------------------------
-- Author: Elex
-- Date: 2025-04-21 Monday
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
local HolyLandFactionKingdomCell_ui = class("HolyLandFactionKingdomCell_ui")

--#ui propertys


--#function
function HolyLandFactionKingdomCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandFactionKingdomCell_ui.new()
	CustomUtility:LoadUi("HolyLandFactionKingdomCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandFactionKingdomCell_ui:initLang()
end

function HolyLandFactionKingdomCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandFactionKingdomCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandFactionKingdomCell_ui:onRewardBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardBtnClicked", pSender, event)
end

return HolyLandFactionKingdomCell_ui

