----------------------------
-- Author: Elex
-- Date: 2020-05-25 Monday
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
local AuctionHouseCell_ui = class("AuctionHouseCell_ui")

--#ui propertys


--#function
function AuctionHouseCell_ui:create(owner, viewType, paramTable)
	local ret = AuctionHouseCell_ui.new()
	CustomUtility:LoadUi("AuctionHouseCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AuctionHouseCell_ui:initLang()
end

function AuctionHouseCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AuctionHouseCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AuctionHouseCell_ui:onGivePriceClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGivePriceClicked", pSender, event)
end

function AuctionHouseCell_ui:onAddPriceClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddPriceClicked", pSender, event)
end

return AuctionHouseCell_ui

