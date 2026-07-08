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
local FactionKingdomFallingStoneView_ui = class("FactionKingdomFallingStoneView_ui")

--#ui propertys


--#function
function FactionKingdomFallingStoneView_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomFallingStoneView_ui.new()
	CustomUtility:LoadUi("FactionKingdomFallingStoneView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomFallingStoneView_ui:initLang()
end

function FactionKingdomFallingStoneView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomFallingStoneView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomFallingStoneView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return FactionKingdomFallingStoneView_ui

