----------------------------
-- Author: Elex
-- Date: 2022-12-20 Tuesday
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
local FactionKingdomStoreCell_ui = class("FactionKingdomStoreCell_ui")

--#ui propertys


--#function
function FactionKingdomStoreCell_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomStoreCell_ui.new()
	CustomUtility:LoadUi("FactionKingdomStoreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomStoreCell_ui:initLang()
end

function FactionKingdomStoreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomStoreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomStoreCell_ui:onControlButtonBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButtonBuy", pSender, event)
end

return FactionKingdomStoreCell_ui

